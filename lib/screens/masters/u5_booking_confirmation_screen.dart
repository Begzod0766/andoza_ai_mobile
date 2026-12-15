import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/common/phone_field.dart';
import '../../config/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/business_provider.dart';
import '../../models/api/apartment.dart';
import '../../models/api/room_out.dart';
import '../../providers/apartment_provider.dart';
import '../../providers/estimate_api_provider.dart';
import '../../providers/room_persistence_provider.dart';
import '../../providers/room_provider.dart';
import '../../providers/masters_provider.dart';
import '../../services/analytics_service.dart';
import '../../widgets/registration_required_sheet.dart';
import 'master_not_found.dart';
import '../../utils/currency.dart';
import '../../utils/phone.dart';

/// U5: send-smeta sheet — "Loyihangizni [ism]ga yuborasizmi?" The customer
/// picks one of their own saved rooms ([apartmentsProvider]), each with its
/// server smeta; the usta gets that room's latest estimate. With no projects
/// the request goes without a room. (Demo QA 2026-12-15 #1: it used to show a
/// fixed «Mehmonxona ta'miri» over the app's local placeholder estimate.)
class U5BookingConfirmationScreen extends ConsumerStatefulWidget {
  const U5BookingConfirmationScreen({this.master, super.key});

  final MockMaster? master;

  @override
  ConsumerState<U5BookingConfirmationScreen> createState() =>
      _U5BookingConfirmationScreenState();
}

class _U5BookingConfirmationScreenState
    extends ConsumerState<U5BookingConfirmationScreen> {
  final _commentController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _sending = false;
  bool _phoneInvalid = false;

  /// The room the customer picked; null until they pick one (then the
  /// default, [_defaultRoomId], is used).
  String? _pickedRoomId;

  @override
  void initState() {
    super.initState();
    // The usta calls this number back: start from the account's own phone
    // when it has one (OTP accounts do, username accounts don't).
    final auth = ref.read(authStateProvider);
    final phone = auth is AuthAuthenticated ? auth.user.phone : null;
    if (phone != null) _phoneController.text = displayPhone(phone);
  }

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  /// The server id of the room open in the app, or null when it has none. A
  /// room made in the wizard or drawn keeps a local timestamp id; its server
  /// id is the one [roomPersistenceProvider] got back when it was saved. A
  /// room opened from a project already carries its server id.
  String? _activeServerRoomId() {
    final active = ref.read(activeRoomProvider);
    if (active == null) return null;
    final persisted = ref.read(roomPersistenceProvider).valueOrNull;
    if (persisted != null && persisted.clientRoomId == active.id) {
      return persisted.roomId;
    }
    return _uuid.hasMatch(active.id) ? active.id : null;
  }

  /// The customer's rooms, the most recently edited first.
  static List<RoomOut> _roomsOf(List<Apartment> flats) =>
      [for (final a in flats) ...a.rooms]
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  /// Before a pick: the room open in the app when it is one of theirs, else
  /// the one edited last.
  String? _defaultRoomId(List<RoomOut> rooms) {
    if (rooms.isEmpty) return null;
    final active = _activeServerRoomId();
    return rooms.any((r) => r.id == active) ? active : rooms.first.id;
  }

  /// The room this request is about, or null when there is none to send.
  String? _roomToSend() {
    final rooms = _roomsOf(ref.read(apartmentsProvider).valueOrNull ?? const []);
    final picked = _pickedRoomId;
    if (picked != null && rooms.any((r) => r.id == picked)) return picked;
    return _defaultRoomId(rooms);
  }

  /// Sends the request to the usta for real (`POST /leads`); the server adds
  /// the picked room's latest saved estimate. With no room the usta gets the
  /// request without one.
  Future<void> _send(MockMaster m) async {
    // A guest has no phone on the account and no way to be trusted by an
    // usta yet: contacting one needs an account (`POST /leads` 403s too).
    if (!await ensureRegistered(context, ref, 'contact')) return;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // The usta has to be able to call back; the API refuses a number that is
    // not Uzbek with a 422.
    final phone = normalizeUzPhone(_phoneController.text);
    if (phone == null) {
      setState(() => _phoneInvalid = true);
      return;
    }
    final roomId = _roomToSend();
    final analytics = ref.read(analyticsProvider);
    setState(() => _sending = true);
    try {
      await ref
          .read(businessRepositoryProvider)
          .sendLead(
            m.master.id,
            roomId: roomId,
            message: _commentController.text,
            contactPhone: phone,
          );
      analytics.leadSent();
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.mastersEstimateSent)));
    } catch (e) {
      if (mounted) setState(() => _sending = false);
      if (mounted && await handleRegistrationRequired(context, e)) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.mastersSendFailed)));
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = widget.master;
    if (m == null) return const MasterNotFoundScreen();
    final flats = ref.watch(apartmentsProvider);

    return Scaffold(
      backgroundColor: DesignTokens.backgroundLight,
      appBar: AppBar(
        backgroundColor: DesignTokens.backgroundLight,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(
                  DesignTokens.screenPaddingHorizontal,
                ),
                children: [
                  Text(
                    l10n.mastersSendConfirmTitle(
                      m.master.name.split(' ').first,
                    ),
                    style: DesignTokens.heading3,
                  ),
                  const SizedBox(height: DesignTokens.spacingLg),
                  Text(l10n.mastersProjectPickTitle, style: DesignTokens.subtitle2),
                  const SizedBox(height: DesignTokens.spacingSm),
                  flats.when(
                    skipLoadingOnRefresh: false,
                    loading: () => const Padding(
                      padding: EdgeInsets.all(DesignTokens.spacingMd),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, _) => _Card(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.mastersProjectsLoadFailed,
                              style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref.invalidate(apartmentsProvider),
                            child: Text(l10n.actionRetry),
                          ),
                        ],
                      ),
                    ),
                    data: (list) {
                      final rooms = _roomsOf(list);
                      if (rooms.isEmpty) {
                        return _Card(
                          child: Text(
                            l10n.mastersNoProjects,
                            style: DesignTokens.body2.copyWith(color: DesignTokens.textGray),
                          ),
                        );
                      }
                      final names = {for (final a in list) a.id: a.name};
                      final selected = _roomToSend();
                      return _Card(
                        padding: EdgeInsets.zero,
                        child: RadioGroup<String>(
                          groupValue: selected,
                          onChanged: (id) => setState(() => _pickedRoomId = id),
                          child: Column(
                            children: [
                              for (final r in rooms)
                                _RoomOption(room: r, projectName: names[r.apartmentId] ?? r.name),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: DesignTokens.spacingLg),
                  PhoneField(
                    controller: _phoneController,
                    label: l10n.mastersPhoneLabel,
                    errorText: _phoneInvalid ? l10n.phoneErrorInvalid : null,
                    border: const OutlineInputBorder(),
                    onChanged: (_) {
                      if (_phoneInvalid) setState(() => _phoneInvalid = false);
                    },
                  ),
                  const SizedBox(height: DesignTokens.spacingSm),
                  TextField(
                    controller: _commentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: l10n.mastersCommentHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spacingSm),
                  Text(
                    l10n.mastersEstimateNote,
                    style: DesignTokens.caption.copyWith(
                      color: DesignTokens.textGray,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(
                DesignTokens.screenPaddingHorizontal,
              ),
              child: SizedBox(
                width: double.infinity,
                height: DesignTokens.buttonHeightLarge,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DesignTokens.accentOrangeStrong,
                  ),
                  onPressed: _sending ? null : () => _send(m),
                  child: Text(l10n.mastersSend),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(DesignTokens.spacingMd)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  // A Material, not a decorated box: the room options are list tiles, and
  // their ink needs a Material under them.
  @override
  Widget build(BuildContext context) => Material(
        color: DesignTokens.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          side: const BorderSide(color: DesignTokens.borderGray),
        ),
        child: Padding(padding: padding, child: SizedBox(width: double.infinity, child: child)),
      );
}

/// One of the customer's rooms: the project's name, then the room, its floor
/// area and its server smeta (the figure the usta will get).
class _RoomOption extends ConsumerWidget {
  const _RoomOption({required this.room, required this.projectName});

  final RoomOut room;
  final String projectName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final total = ref
        .watch(roomEstimateProvider((roomId: room.id, version: room.updatedAt.microsecondsSinceEpoch)))
        .valueOrNull
        ?.totalUzs;
    final area = room.floorArea;
    final details = [
      if (room.name != projectName) room.name,
      if (area != null) l10n.homeAreaValue(area.toStringAsFixed(1)),
      total == null ? '…' : formatSom(total, l10n),
    ].join(' · ');
    return RadioListTile<String>(
      value: room.id,
      title: Text(projectName, style: DesignTokens.subtitle2),
      subtitle: Text(details, style: DesignTokens.body2.copyWith(color: DesignTokens.textGray)),
    );
  }
}
