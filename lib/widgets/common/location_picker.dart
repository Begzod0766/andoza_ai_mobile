import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'osm_attribution.dart';

/// Where the map opens when nothing is chosen yet: central Tashkent.
const _tashkent = LatLng(41.2995, 69.2401);

/// Full-screen map to choose one point: tap the map to drop the pin, then
/// confirm. Uses the free OSM tiles the rest of the app already shows.
/// Pops with the chosen [LatLng], or null when closed.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({this.initial, super.key});

  final LatLng? initial;

  /// Pushes the picker on the root navigator so it covers the bottom bar.
  static Future<LatLng?> pick(BuildContext context, {LatLng? initial}) {
    return Navigator.of(context, rootNavigator: true).push<LatLng>(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => LocationPickerScreen(initial: initial)),
    );
  }

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late LatLng? _point = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final point = _point;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.actionClose,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l10n.locationPickerTitle, style: DesignTokens.heading3),
      ),
      body: Stack(children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: widget.initial ?? _tashkent,
            initialZoom: widget.initial == null ? 11 : 15,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onTap: (_, p) => setState(() => _point = p),
          ),
          children: [
            osmTileLayer(),
            if (point != null)
              MarkerLayer(markers: [
                Marker(
                  point: point,
                  width: 40,
                  height: 40,
                  alignment: Alignment.topCenter,
                  child: const Icon(Icons.location_on, color: DesignTokens.errorRed, size: 40),
                ),
              ]),
            const OsmAttribution(),
          ],
        ),
        Positioned(
          left: DesignTokens.spacingMd,
          right: DesignTokens.spacingMd,
          top: DesignTokens.spacingMd,
          child: IgnorePointer(
            child: Material(
              color: DesignTokens.white,
              elevation: 2,
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              child: Padding(
                padding: const EdgeInsets.all(DesignTokens.spacingSm),
                child: Text(l10n.locationPickerHint, textAlign: TextAlign.center, style: DesignTokens.body2),
              ),
            ),
          ),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spacingMd),
          child: FilledButton(
            onPressed: point == null ? null : () => Navigator.of(context).pop(point),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            child: Text(l10n.locationPickerConfirm),
          ),
        ),
      ),
    );
  }
}

/// A form section for the usta's map point: a small read-only map with the
/// pin once one is chosen (or "not chosen"), and a button to pick or move it.
class LocationField extends StatelessWidget {
  const LocationField({required this.point, required this.onChanged, super.key});

  final LatLng? point;
  final ValueChanged<LatLng> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await LocationPickerScreen.pick(context, initial: point);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = point;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.ustaLocationTitle, style: DesignTokens.subtitle2),
      const SizedBox(height: DesignTokens.spacingSm),
      if (p == null)
        Text(l10n.ustaLocationNone, style: DesignTokens.body2.copyWith(color: DesignTokens.textGray))
      else
        SizedBox(
          key: const ValueKey('location-preview'),
          height: 140,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            child: FlutterMap(
              // A new point re-centres the preview.
              key: ValueKey(p),
              options: MapOptions(
                initialCenter: p,
                initialZoom: 14,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
              ),
              children: [
                osmTileLayer(),
                MarkerLayer(markers: [
                  Marker(
                    point: p,
                    width: 32,
                    height: 32,
                    alignment: Alignment.topCenter,
                    child: const Icon(Icons.location_on, color: DesignTokens.errorRed, size: 32),
                  ),
                ]),
                const OsmAttribution(),
              ],
            ),
          ),
        ),
      const SizedBox(height: DesignTokens.spacingXs),
      Text(l10n.ustaLocationPrivacy, style: DesignTokens.caption.copyWith(color: DesignTokens.textGray)),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => _pick(context),
          icon: const Icon(Icons.map_outlined),
          label: Text(p == null ? l10n.ustaLocationPick : l10n.ustaLocationChange),
        ),
      ),
    ]);
  }
}
