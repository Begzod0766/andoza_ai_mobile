import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../config/design_tokens.dart';
import '../../features/masters/master_search.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/masters_provider.dart';
import '../../widgets/common/app_image.dart';
import '../../widgets/common/load_status.dart';
import '../../widgets/common/osm_attribution.dart';

/// U1: Ustalar map view — craftsman pins color-coded by trade, search,
/// profession filter chips, map/list toggle. Privacy rule: pins show
/// approximate area only (no exact address) — enforced by only ever
/// rendering [MockMaster.areaName] + distance, never a street address.
class U1MastersIntroScreen extends ConsumerStatefulWidget {
  const U1MastersIntroScreen({super.key});

  @override
  ConsumerState<U1MastersIntroScreen> createState() =>
      _U1MastersIntroScreenState();
}

class _U1MastersIntroScreenState extends ConsumerState<U1MastersIntroScreen> {
  Trade? _filter;
  String _query = '';
  final _map = MapController();

  /// Opens the search list (U3) from where the map is; «Xaritada» there
  /// brings the search back here and the map frames its results.
  Future<void> _openSearch() async {
    final result = await context.push<MastersSearchResult>(
      '/masters/u3',
      extra: MastersSearchResult(query: _query, trade: _filter),
    );
    if (result == null || !mounted) return;
    setState(() {
      _query = result.query;
      _filter = result.trade;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _frameResults());
  }

  /// Moves the camera onto the matching pins. Craftsmen without a location
  /// are in the list only, so they don't count here.
  void _frameResults() {
    if (!mounted) return;
    final points = [
      for (final m in filterMasters(
        ref.read(mockMastersProvider),
        query: _query,
        trade: _filter,
      ))
        if (m.master.latitude != null && m.master.longitude != null)
          LatLng(m.master.latitude!, m.master.longitude!),
    ];
    if (points.isEmpty) return;
    if (points.length == 1) {
      _map.move(points.first, 14);
      return;
    }
    _map.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.fromLTRB(48, 180, 48, 96),
        maxZoom: 15,
      ),
    );
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allMasters = ref.watch(mockMastersProvider);
    // The map can't show "nobody here" while the list is still on its way,
    // or when it never arrived — say which, with a retry.
    final status = loadStatus(
      isEmpty: allMasters.isEmpty,
      loading: ref.watch(mastersLoadingProvider),
      error: ref.watch(mastersLoadErrorProvider),
      onRetry: () => ref.invalidate(mastersSource),
    );
    final masters = filterMasters(allMasters, query: _query, trade: _filter);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _map,
              options: const MapOptions(
                initialCenter: LatLng(41.2995, 69.2401),
                initialZoom: 12,
              ),
              children: [
                osmTileLayer(),
                MarkerClusterLayerWidget(
                  options: MarkerClusterLayerOptions(
                    maxClusterRadius: 45,
                    size: const Size(44, 44),
                    markers: [
                      for (final m in masters)
                        if (m.master.latitude != null &&
                            m.master.longitude != null)
                          Marker(
                            point: LatLng(
                              m.master.latitude!,
                              m.master.longitude!,
                            ),
                            width: 44,
                            height: 44,
                            child: Semantics(
                              button: true,
                              label: m.master.name,
                              excludeSemantics: true,
                              child: GestureDetector(
                                onTap: () => _showPinSheet(context, m),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Color(m.trade.colorValue),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: DesignTokens.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      m.trade.emoji,
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                    ],
                    builder: (context, clusterMarkers) {
                      return Container(
                        decoration: BoxDecoration(
                          color: DesignTokens.primaryBlue,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: DesignTokens.white,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '${clusterMarkers.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const OsmAttribution(),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(DesignTokens.spacingMd),
              child: Column(
                children: [
                  // A button, not a field: searching happens on the list
                  // page (U3), which has room for suggestions and results.
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusFull,
                      ),
                      onTap: _openSearch,
                      child: Ink(
                        padding: const EdgeInsets.only(
                          left: DesignTokens.spacingMd,
                        ),
                        decoration: BoxDecoration(
                          color: DesignTokens.white,
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusFull,
                          ),
                          boxShadow: const [DesignTokens.shadowCard],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search,
                              color: DesignTokens.textGray,
                            ),
                            const SizedBox(width: DesignTokens.spacingSm),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                child: Text(
                                  _query.isEmpty
                                      ? l10n.mastersSearchHint
                                      : _query,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DesignTokens.bodyMedium.copyWith(
                                    color: _query.isEmpty
                                        ? DesignTokens.textGray
                                        : DesignTokens.textDark,
                                  ),
                                ),
                              ),
                            ),
                            if (_query.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.close),
                                tooltip: l10n.actionClose,
                                onPressed: () => setState(() => _query = ''),
                              )
                            else
                              const SizedBox(width: DesignTokens.spacingMd),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spacingSm),
                  ShaderMask(
                    shaderCallback: (bounds) {
                      return const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Colors.black, Colors.black, Colors.transparent],
                        stops: [0.0, 0.88, 1.0],
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.dstIn,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _TradeChip(
                            label: l10n.shopFilterAll,
                            selected: _filter == null,
                            onTap: () => setState(() => _filter = null),
                          ),
                          for (final trade in Trade.values)
                            Padding(
                              padding: const EdgeInsets.only(
                                left: DesignTokens.spacingSm,
                              ),
                              child: _TradeChip(
                                label: '${trade.emoji} ${trade.label(l10n)}',
                                selected: _filter == trade,
                                onTap: () => setState(() => _filter = trade),
                              ),
                            ),
                          // Trailing spacer so the gradient fades over blank
                          // space rather than clipping the last chip's text.
                          const SizedBox(width: DesignTokens.spacingMd),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: DesignTokens.spacingMd,
            top: 140,
            child: SafeArea(
              child: FloatingActionButton.small(
                onPressed: _openSearch,
                backgroundColor: DesignTokens.white,
                tooltip: l10n.a11yMastersListView,
                child: const Icon(
                  Icons.view_list,
                  color: DesignTokens.primaryBlue,
                ),
              ),
            ),
          ),
          if (status != null)
            Center(
              child: Container(
                margin: const EdgeInsets.all(DesignTokens.spacingLg),
                decoration: BoxDecoration(
                  color: DesignTokens.white,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
                  boxShadow: const [DesignTokens.shadowCard],
                ),
                child: status,
              ),
            ),
        ],
      ),
    );
  }

  void _showPinSheet(BuildContext context, MockMaster m) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => _PinSheet(master: m),
    );
  }
}

class _TradeChip extends StatelessWidget {
  const _TradeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: DesignTokens.white,
      selectedColor: DesignTokens.primaryBlue,
      labelStyle: DesignTokens.caption.copyWith(
        color: selected ? DesignTokens.white : DesignTokens.textDark,
      ),
    );
  }
}

/// U2: selected-pin bottom sheet.
class _PinSheet extends StatelessWidget {
  const _PinSheet({required this.master});

  final MockMaster master;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(DesignTokens.spacingLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Builder(
                    builder: (context) {
                      final initial = CircleAvatar(
                        radius: 28,
                        backgroundColor: Color(master.trade.colorValue),
                        child: Text(
                          master.initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                      );
                      final url = master.master.avatar;
                      if (url == null) return initial;
                      return ClipOval(
                        child: AppImage(
                          url: url,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          placeholder: initial,
                          errorWidget: initial,
                        ),
                      );
                    },
                  ),
                  if (master.isOnline)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: DesignTokens.successGreen,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: DesignTokens.white,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: DesignTokens.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(master.master.name, style: DesignTokens.subtitle1),
                    Text(
                      '${master.trade.emoji} ${master.trade.label(l10n)}',
                      style: DesignTokens.body2,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacingMd),
          Row(
            children: [
              const Icon(
                Icons.star,
                color: DesignTokens.accentOrange,
                size: 16,
              ),
              Text(
                // Rating and jobs, like the U3 list card (no reviews count on the
                // backend; QA 2026-12-08 #5).
                ' ${master.master.rating}'
                '${master.jobsCount > 0 ? ' · ${l10n.mastersJobsCount(master.jobsCount)}' : ''}',
                style: DesignTokens.caption,
              ),
              const SizedBox(width: DesignTokens.spacingMd),
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: DesignTokens.textGray,
              ),
              Text(
                master.master.distanceKm != null
                    ? ' ${l10n.mastersAreaDistance(master.areaName, '${master.master.distanceKm}')}'
                    : ' ${master.areaName}',
                style: DesignTokens.caption,
              ),
            ],
          ),
          const SizedBox(height: DesignTokens.spacingLg),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/masters/u4', extra: master);
              },
              child: Text(l10n.mastersViewProfile),
            ),
          ),
        ],
      ),
    );
  }
}
