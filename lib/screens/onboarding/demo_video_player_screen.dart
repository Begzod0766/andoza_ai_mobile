import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../config/design_tokens.dart';
import '../../features/demo_videos/demo_videos.dart';
import '../../l10n/app_localizations.dart';

typedef DemoVideoControllerFactory = VideoPlayerController Function(String url);

VideoPlayerController _networkController(String url) =>
    VideoPlayerController.networkUrl(Uri.parse(url));

/// Full-screen player for one role's demo video (`/demo-video/:role`, on the
/// root navigator). Streams the light copy in the app language; tap the
/// video to show or hide the controls.
class DemoVideoPlayerScreen extends StatefulWidget {
  const DemoVideoPlayerScreen({
    super.key,
    required this.role,
    this.controllerFactory = _networkController,
  });

  final DemoVideoRole role;

  /// Tests swap the network controller out.
  final DemoVideoControllerFactory controllerFactory;

  @override
  State<DemoVideoPlayerScreen> createState() => _DemoVideoPlayerScreenState();
}

class _DemoVideoPlayerScreenState extends State<DemoVideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _failed = false;
  bool _controlsVisible = true;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final old = _controller;
    final url = demoVideoUrl(widget.role, Localizations.localeOf(context));
    final controller = widget.controllerFactory(url);
    setState(() {
      _controller = controller;
      _failed = false;
    });
    await old?.dispose();
    try {
      await controller.initialize();
      if (!mounted || _controller != controller) return;
      controller.addListener(_onTick);
      await controller.play();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted && _controller == controller) setState(() => _failed = true);
    }
  }

  void _onTick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  bool get _ended {
    final v = _controller!.value;
    return v.duration > Duration.zero && v.position >= v.duration;
  }

  void _togglePlay() {
    final c = _controller!;
    if (c.value.isPlaying) {
      c.pause();
    } else {
      if (_ended) c.seekTo(Duration.zero);
      c.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = _controller;
    final ready = c != null && c.value.isInitialized && !_failed;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: _failed
                  ? _ErrorView(onRetry: _load)
                  : !ready
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: DesignTokens.white,
                      ),
                    )
                  : GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () =>
                          setState(() => _controlsVisible = !_controlsVisible),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: c.value.aspectRatio,
                          child: VideoPlayer(c),
                        ),
                      ),
                    ),
            ),
            if (ready && _controlsVisible) ...[
              Center(
                child: IconButton.filled(
                  key: const ValueKey('demo-video-play-pause'),
                  iconSize: 48,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: DesignTokens.white,
                  ),
                  tooltip: c.value.isPlaying
                      ? l10n.demoVideoPause
                      : l10n.demoVideoPlay,
                  icon: Icon(
                    c.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  ),
                  onPressed: _togglePlay,
                ),
              ),
              Positioned(
                left: DesignTokens.spacingMd,
                right: DesignTokens.spacingMd,
                bottom: DesignTokens.spacingMd,
                child: _SeekBar(controller: c),
              ),
            ],
            Positioned(
              top: DesignTokens.spacingSm,
              left: DesignTokens.spacingSm,
              child: IconButton.filled(
                key: const ValueKey('demo-video-close'),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: DesignTokens.white,
                ),
                tooltip: l10n.actionClose,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeekBar extends StatelessWidget {
  const _SeekBar({required this.controller});

  final VideoPlayerController controller;

  static String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final v = controller.value;
    final style = DesignTokens.caption.copyWith(color: DesignTokens.white);
    return Row(
      children: [
        Text(_fmt(v.position), style: style),
        const SizedBox(width: DesignTokens.spacingSm),
        Expanded(
          child: SizedBox(
            // A tall hit area: the bar itself is thin.
            height: 32,
            child: Center(
              child: VideoProgressIndicator(
                controller,
                allowScrubbing: true,
                padding: const EdgeInsets.symmetric(vertical: 12),
                colors: const VideoProgressColors(
                  playedColor: DesignTokens.accentOrange,
                  bufferedColor: Colors.white38,
                  backgroundColor: Colors.white24,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: DesignTokens.spacingSm),
        Text(_fmt(v.duration), style: style),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: DesignTokens.white,
              size: DesignTokens.iconXl,
            ),
            const SizedBox(height: DesignTokens.spacingMd),
            Text(
              l10n.demoVideoError,
              textAlign: TextAlign.center,
              style: DesignTokens.body2.copyWith(color: DesignTokens.white),
            ),
            const SizedBox(height: DesignTokens.spacingMd),
            FilledButton(onPressed: onRetry, child: Text(l10n.actionRetry)),
          ],
        ),
      ),
    );
  }
}

/// Seller and usta panel header button: plays that role's video directly.
class DemoVideoPanelButton extends StatelessWidget {
  const DemoVideoPanelButton({super.key, required this.role});

  final DemoVideoRole role;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: ValueKey('demo-video-panel-${role.name}'),
      tooltip: AppLocalizations.of(context)!.demoVideoPanelTooltip,
      icon: const Icon(
        Icons.play_circle_outline,
        color: DesignTokens.primaryBlue,
      ),
      onPressed: () => context.push('/demo-video/${role.name}'),
    );
  }
}
