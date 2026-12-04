import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/common/osm_attribution.dart';

/// Where the map opens when the shop has no point yet: central Tashkent.
const tashkentCenter = LatLng(41.3111, 69.2797);

/// The shop form's optional "where is it on the map" row. Empty, it is one
/// button; set, it says so and offers to move or remove the pin. The map itself
/// opens full screen ([ShopLocationPickerScreen]) — a map inside a scrolling
/// form fights the scroll for every drag.
///
/// The usta profile has its own picker (mobile PR #90, `location_picker.dart`);
/// once both are on main they can share one widget.
class ShopLocationField extends StatelessWidget {
  const ShopLocationField({
    required this.point,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  final LatLng? point;
  final ValueChanged<LatLng?> onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final picked = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ShopLocationPickerScreen(initial: point),
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = point;
    if (p == null) {
      return OutlinedButton.icon(
        onPressed: enabled ? () => _pick(context) : null,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: Text(l10n.shopLocationPick),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.spacingMd,
        DesignTokens.spacingSm,
        DesignTokens.spacingXs,
        DesignTokens.spacingSm,
      ),
      decoration: BoxDecoration(
        color: DesignTokens.white,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
        border: Border.all(color: DesignTokens.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: DesignTokens.primaryBlue),
          const SizedBox(width: DesignTokens.spacingSm),
          Expanded(
            child: Text(
              '${l10n.shopLocationSet} · '
              '${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)}',
              style: DesignTokens.body2,
            ),
          ),
          TextButton(
            onPressed: enabled ? () => _pick(context) : null,
            child: Text(l10n.shopLocationChange),
          ),
          TextButton(
            onPressed: enabled ? () => onChanged(null) : null,
            child: Text(l10n.shopLocationClear),
          ),
        ],
      ),
    );
  }
}

/// Full-screen map with a pin fixed in the middle: the owner drags the map
/// until the pin sits on the shop and taps "Shu joy". Pops the point under the
/// pin, or nothing when closed. No GPS: that would need the location
/// permission, and an owner often fills the form away from the shop.
class ShopLocationPickerScreen extends StatefulWidget {
  const ShopLocationPickerScreen({this.initial, super.key});

  final LatLng? initial;

  @override
  State<ShopLocationPickerScreen> createState() => _ShopLocationPickerScreenState();
}

class _ShopLocationPickerScreenState extends State<ShopLocationPickerScreen> {
  late LatLng _center = widget.initial ?? tashkentCenter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopLocationTitle)),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: _center,
              initialZoom: widget.initial == null ? 12 : 16,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onPositionChanged: (camera, _) => _center = camera.center,
            ),
            children: [
              osmTileLayer(),
              const OsmAttribution(),
            ],
          ),
          // The pin's tip is the point: lift the icon by half its height.
          const IgnorePointer(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 44),
                child: Icon(Icons.location_on, size: 44, color: DesignTokens.errorText),
              ),
            ),
          ),
          Positioned(
            left: DesignTokens.spacingMd,
            right: DesignTokens.spacingMd,
            top: DesignTokens.spacingMd,
            child: Material(
              color: DesignTokens.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(DesignTokens.spacingSm),
                child: Text(
                  l10n.shopLocationHint,
                  textAlign: TextAlign.center,
                  style: DesignTokens.body2,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(DesignTokens.spacingMd),
        child: FilledButton(
          onPressed: () => Navigator.of(context).pop(_center),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          child: Text(l10n.shopLocationConfirm),
        ),
      ),
    );
  }
}
