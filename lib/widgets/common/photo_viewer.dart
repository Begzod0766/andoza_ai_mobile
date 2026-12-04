import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'app_image.dart';

/// One photo for [PhotoViewer]: its URL and an optional caption.
typedef ViewerPhoto = ({String url, String? caption});

/// Full-screen photo viewer: swipe between photos, pinch to zoom, close with
/// the X (or system back). Open it with [PhotoViewer.open].
class PhotoViewer extends StatefulWidget {
  const PhotoViewer({required this.photos, this.initialIndex = 0, super.key});

  final List<ViewerPhoto> photos;
  final int initialIndex;

  /// Pushes the viewer on the root navigator so it covers the bottom bar.
  static Future<void> open(BuildContext context, List<ViewerPhoto> photos, {int initialIndex = 0}) {
    return Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PhotoViewer(photos: photos, initialIndex: initialIndex),
      ),
    );
  }

  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final PageController _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = widget.photos[_index].caption;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          tooltip: l10n.actionClose,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: widget.photos.length > 1
            ? Text('${_index + 1} / ${widget.photos.length}', style: const TextStyle(color: Colors.white))
            : null,
        centerTitle: true,
      ),
      body: Column(children: [
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.photos.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Center(
                child: AppImage(
                  url: widget.photos[i].url,
                  fit: BoxFit.contain,
                  // Static, like the portfolio grid: a spinner never settles in tests.
                  placeholder: const Center(child: Icon(Icons.image_outlined, color: Colors.white24, size: 48)),
                  errorWidget: const Center(
                    child: Icon(Icons.image_not_supported_outlined, color: Colors.white54, size: 48),
                  ),
                ),
              ),
            ),
          ),
        ),
        if ((caption ?? '').isNotEmpty)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(caption!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
            ),
          ),
      ]),
    );
  }
}
