// The preview receives only this pick's GLB, never a URL or user-supplied script.
(() => {
  const T = Studio3D;
  const send = value => SellerPreview.postMessage(JSON.stringify(value));
  const fail = () => send({error:true});
  const manager = new T.LoadingManager();
  manager.setURLModifier(url => {
    if (/^(blob:|data:)/i.test(url)) return url;
    throw Error('Embedded resources only');
  });
  const draco = new T.DRACOLoader(manager).setWorkerLimit(2);
  // No network/file access from the document or its worker.
  draco._loadLibrary = async name => name.endsWith('.wasm')
    ? Uint8Array.from(atob(dracoWasm), c => c.charCodeAt(0)).buffer : dracoJS;
  let buffer, offset = 0, yaw = 0, pivot, draw;
  window.beginModel = length => { buffer = new Uint8Array(length); offset = 0; };
  window.appendModel = encoded => {
    const raw = atob(encoded);
    for (let i=0; i<raw.length; i++) buffer[offset++] = raw.charCodeAt(i);
  };
  window.turnModel = degrees => {
    yaw = degrees;
    if (pivot) {
      pivot.rotation.y = yaw * Math.PI / 180;
      draw();
    }
  };
  window.showModel = async () => {
    try {
      const gltf = await new T.GLTFLoader(manager).setDRACOLoader(draco)
        .setMeshoptDecoder(T.MeshoptDecoder).parseAsync(buffer.buffer, '');
      const model = gltf.scene;
      const box = new T.Box3().setFromObject(model, true);
      const size = box.getSize(new T.Vector3());
      const max = Math.max(size.x,size.y,size.z);
      if (box.isEmpty() || !Number.isFinite(max) || max <= 0) throw Error('Empty model');
      // Studio extractSceneInfo: mm, cm, feet, metres; clamp the longest side to 4 m.
      const scale = Math.min(4/max, max>400 ? .001 : max>10 ? .01 : max>=5 ? .3048 : 1);
      const cm = v => Math.round(Number((v*scale).toFixed(4))*10000)/100;
      send({size:[cm(size.x),cm(size.z),cm(size.y)]});
      const renderer = new T.WebGLRenderer({antialias:true,alpha:true});
      renderer.setPixelRatio(Math.min(devicePixelRatio,2));
      const canvas = renderer.domElement;
      document.body.appendChild(canvas);
      canvas.addEventListener('webglcontextlost',fail);
      const scene = new T.Scene();
      const room = new T.RoomEnvironment();
      const pmrem = new T.PMREMGenerator(renderer);
      const env = pmrem.fromScene(room, .04);
      scene.environment = env.texture;
      room.dispose(); pmrem.dispose();
      scene.add(new T.HemisphereLight(0xffffff,0xaaaabb,1.3));
      const sun = new T.DirectionalLight(0xfff8e9,1.6);
      sun.position.set(3,5,4); scene.add(sun);
      const center = box.getCenter(new T.Vector3());
      const frame = new T.Group();
      frame.position.copy(center).multiplyScalar(-1);
      frame.add(model);
      pivot = new T.Group();
      pivot.add(frame);
      pivot.scale.setScalar(2/size.length());
      scene.add(pivot);
      const arrow = new T.ArrowHelper(new T.Vector3(0,0,1),
        new T.Vector3(0,-size.y/size.length(),.88),.43,0x2468d8,.18,.15);
      scene.add(arrow);
      const camera = new T.PerspectiveCamera(38,1,.01,100);
      const orbit = new T.OrbitControls(camera,canvas);
      orbit.enablePan = false; orbit.minDistance=.4; orbit.maxDistance=14;
      draw = () => renderer.render(scene,camera);
      orbit.addEventListener('change',draw);
      function fit(){
        camera.aspect=innerWidth/Math.max(innerHeight,1);
        camera.updateProjectionMatrix();
        renderer.setSize(innerWidth,innerHeight);
        camera.position.set(.58,.52,1).normalize().multiplyScalar(3.4/Math.min(1,camera.aspect));
        orbit.update(); draw();
      }
      window.resetCamera=fit;
      window.addEventListener('resize',fit);
      fit(); window.turnModel(yaw);
      send({ready:true});
      window.addEventListener('pagehide',()=>{
        orbit.dispose(); env.dispose(); renderer.dispose();
      },{once:true});
    } catch(e) { fail(); }
    finally { buffer=null; draco.dispose(); }
  };
})();
