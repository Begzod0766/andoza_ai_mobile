import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../widgets/common/phone_field.dart';
import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business_profile.dart';
import '../../providers/business_provider.dart';
import '../../utils/phone.dart';
import 'shop_location_field.dart';

/// Edit the shop's own public profile. Moderation status is not the owner's to change.
class EditShopScreen extends ConsumerStatefulWidget {
  const EditShopScreen({super.key});

  @override
  ConsumerState<EditShopScreen> createState() => _EditShopScreenState();
}

class _EditShopScreenState extends ConsumerState<EditShopScreen> {
  final _name = TextEditingController();
  final _district = TextEditingController();
  final _phone = TextEditingController();
  final _telegram = TextEditingController();
  final _address = TextEditingController();
  final _landmark = TextEditingController();
  late final _fields = [_name, _district, _phone, _telegram, _address, _landmark];
  LatLng? _savedPoint;
  LatLng? _point;
  bool _loaded = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // A message about the last save no longer holds once a field changes.
    for (final c in _fields) {
      c.addListener(_clearError);
    }
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(ShopProfile s) {
    _loaded = true;
    _name.text = s.name;
    _district.text = s.district ?? '';
    _phone.text = displayPhone(s.phone ?? '');
    _telegram.text = s.telegram ?? '';
    _address.text = s.address ?? '';
    _landmark.text = s.landmark ?? '';
    _savedPoint = _point = s.point;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final router = GoRouter.of(context);
    // A name of spaces alone is refused by the API with a 422, and a number
    // has to be an Uzbek one; say which, here.
    if (_name.text.trim().isEmpty) {
      setState(() => _error = l10n.businessErrorName);
      return;
    }
    final phone = normalizeUzPhone(_phone.text);
    if (phone == null && !isPhoneBlank(_phone.text)) {
      setState(() => _error = l10n.phoneErrorInvalid);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(businessRepositoryProvider).updateShop(
            name: _name.text.trim(),
            district: _district.text.trim(),
            phone: phone,
            telegram: _telegram.text.trim(),
            address: _address.text.trim(),
            landmark: _landmark.text.trim(),
            // Only a moved or removed pin is sent; an untouched one is left alone.
            point: _point != _savedPoint ? _point : null,
            clearPoint: _point == null && _savedPoint != null,
          );
      ref.invalidate(myShopProvider);
      router.pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l10n.ustaEditFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shop = ref.watch(myShopProvider);
    if (!_loaded && shop.valueOrNull != null) _fill(shop.value!);
    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      appBar: AppBar(
        backgroundColor: DesignTokens.backgroundLight,
        elevation: 0,
        title: Text(l10n.shopEditTitle, style: DesignTokens.heading3),
      ),
      body: !_loaded
          ? Center(
              child: shop.hasError ? Text(l10n.businessLoadFailed) : const CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(DesignTokens.screenPaddingHorizontal),
              children: [
                TextField(controller: _name, decoration: InputDecoration(labelText: l10n.businessFieldShopName)),
                const SizedBox(height: DesignTokens.spacingSm),
                TextField(controller: _district, decoration: InputDecoration(labelText: l10n.businessFieldDistrict)),
                const SizedBox(height: DesignTokens.spacingSm),
                TextField(controller: _address, decoration: InputDecoration(labelText: l10n.businessFieldAddress)),
                const SizedBox(height: DesignTokens.spacingSm),
                TextField(controller: _landmark, decoration: InputDecoration(labelText: l10n.businessFieldLandmark)),
                const SizedBox(height: DesignTokens.spacingSm),
                ShopLocationField(
                  point: _point,
                  enabled: !_saving,
                  onChanged: (p) => setState(() {
                    _point = p;
                    _error = null;
                  }),
                ),
                const SizedBox(height: DesignTokens.spacingSm),
                PhoneField(controller: _phone, label: l10n.businessFieldPhone, hint: null),
                const SizedBox(height: DesignTokens.spacingSm),
                TextField(controller: _telegram, decoration: InputDecoration(labelText: l10n.businessFieldTelegram)),
                const SizedBox(height: DesignTokens.spacingMd),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: DesignTokens.spacingSm),
                    child: Text(_error!, style: DesignTokens.body2.copyWith(color: DesignTokens.errorText)),
                  ),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  child: Text(l10n.ustaEditSave),
                ),
              ],
            ),
    );
  }
}
