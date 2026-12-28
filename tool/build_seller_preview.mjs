// node tool/build_seller_preview.mjs /path/to/frontend
import { createRequire } from 'node:module';
import { readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
const root = resolve(process.argv[2]);
const load = createRequire(root + '/package.json');
const read = path => readFileSync(root + '/node_modules/' + path, 'utf8');
if (JSON.parse(read('three/package.json')).version !== '0.165.0') throw Error('Check Draco loader before upgrading');
const {outputFiles} = load('esbuild').buildSync({
  stdin:{resolveDir:root,contents:`
    export {Scene,Group,Vector3,Box3,WebGLRenderer,PerspectiveCamera,
      HemisphereLight,DirectionalLight,ArrowHelper,PMREMGenerator,LoadingManager} from "three";
    export {GLTFLoader} from "three/addons/loaders/GLTFLoader.js";
    export {DRACOLoader} from "three/addons/loaders/DRACOLoader.js";
    export {MeshoptDecoder} from "three/addons/libs/meshopt_decoder.module.js";
    export {OrbitControls} from "three/addons/controls/OrbitControls.js";
    export {RoomEnvironment} from "three/addons/environments/RoomEnvironment.js";
  `},bundle:true,minify:true,write:false,format:'iife',globalName:'Studio3D'
});
const dir='three/examples/jsm/libs/draco/gltf/';
const wasm=readFileSync(root+'/node_modules/'+dir+'draco_decoder.wasm').toString('base64');
const vendor=outputFiles[0].text+'\nconst dracoJS='+ JSON.stringify(read(dir+'draco_wasm_wrapper.js'))+';\nconst dracoWasm="'+wasm+'";';
writeFileSync('assets/seller_preview/vendor.js',vendor);
writeFileSync('assets/seller_preview/NOTICES.txt','Three.js\n'+read('three/LICENSE')+'\nMeshoptimizer\n'+read('meshoptimizer/LICENSE.md')+'\nDraco decoder — Copyright Google LLC, Apache License 2.0\n'+read('aria-query/LICENSE'));
