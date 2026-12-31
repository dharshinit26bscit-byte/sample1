import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/auth_store.dart';
import '../providers/poll_store.dart';
import '../services/firestore_location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/consensus_meter.dart';
import '../widgets/live_poll_chart.dart';
import '../widgets/poll_card.dart';
import '../widgets/poll_discussion_sheet.dart';

/// Global Opinion Map with interactive colourful location markers and
/// Firebase Firestore location indexing.
class OpinionMapScreen extends StatefulWidget {
  const OpinionMapScreen({
    super.key,
    required this.store,
    this.authStore,
    this.showMapWidget = true,
  });

  final PollStore store;
  final AuthStore? authStore;
  final bool showMapWidget;

  @override
  State<OpinionMapScreen> createState() => _OpinionMapScreenState();
}

class _OpinionMapScreenState extends State<OpinionMapScreen> {
  static const double _userLat = 11.0168;
  static const double _userLng = 76.9558;

  bool _nearbyOnly = false;
  late bool _mapView = widget.showMapWidget;

  Color _markerColorFor(PollCategory category) {
    return switch (category) {
      PollCategory.design => PollivaColors.royalPurple,
      PollCategory.tech => PollivaColors.electricBlue,
      PollCategory.campus => PollivaColors.vividViolet,
      PollCategory.product => const Color(0xFF9333EA),
      PollCategory.lifestyle => const Color(0xFF0EA5E9),
      PollCategory.all => PollivaColors.royalPurple,
    };
  }

  List<Poll> _visibleGeoPolls() {
    final allGeo = widget.store.geoPolls;
    if (!_nearbyOnly) return allGeo;
    return allGeo.where((poll) {
      final loc = poll.location;
      if (loc == null) return false;
      final km = FirestoreLocationService.distanceKm(
        lat1: _userLat,
        lon1: _userLng,
        lat2: loc.latitude,
        lon2: loc.longitude,
      );
      return km <= 300.0;
    }).toList();
  }

  void _openMarkerDetails(Poll poll) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PollivaColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: widget.store,
          builder: (context, _) {
            final current = widget.store.allPolls.firstWhere(
              (p) => p.id == poll.id,
              orElse: () => poll,
            );
            final loc = current.location;
            final isAnon = widget.authStore?.anonymousMode ?? false;

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: PollivaColors.borderViolet,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (loc != null)
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: PollivaColors.brandGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: PollivaColors.pureWhite,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.placeName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: PollivaColors.inkIndigo,
                                  ),
                                ),
                                Text(
                                  '${loc.region} · ${loc.latitude.toStringAsFixed(2)}, ${loc.longitude.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: PollivaColors.mutedSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ConsensusMiniBadge(poll: current),
                        ],
                      ),
                    const SizedBox(height: 14),
                    PollCard(
                      poll: current,
                      isAnonymousMode: isAnon,
                      onVote: (optionId) => widget.store.vote(
                        current.id,
                        optionId,
                        anonymous: isAnon,
                      ),
                      onToggleBookmark: () =>
                          widget.store.toggleBookmark(current.id),
                      onOpenLiveCharts: () {
                        Navigator.pop(sheetContext);
                        showLivePollResultsSheet(
                          context,
                          store: widget.store,
                          pollId: current.id,
                          isAnonymousMode: isAnon,
                        );
                      },
                      onOpenDiscussion: () {
                        Navigator.pop(sheetContext);
                        showPollDiscussionSheet(
                          context,
                          store: widget.store,
                          pollId: current.id,
                          authStore: widget.authStore,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final geoPolls = _visibleGeoPolls();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: PollivaColors.brandGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.public_rounded,
                        color: PollivaColors.pureWhite,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Global Opinion Map',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: PollivaColors.inkIndigo,
                            ),
                          ),
                          Text(
                            'Tap any colourful marker to view poll details & results',
                            style: textTheme.bodySmall?.copyWith(
                              color: PollivaColors.mutedSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ChoiceChip(
                      selected: !_nearbyOnly,
                      onSelected: (_) => setState(() => _nearbyOnly = false),
                      label: const Text('All Global'),
                      showCheckmark: false,
                      selectedColor: PollivaColors.royalPurple,
                      backgroundColor: PollivaColors.pureWhite,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: !_nearbyOnly
                            ? PollivaColors.pureWhite
                            : PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      selected: _nearbyOnly,
                      onSelected: (_) => setState(() => _nearbyOnly = true),
                      label: const Text('Nearby (300 km)'),
                      showCheckmark: false,
                      selectedColor: PollivaColors.electricBlue,
                      backgroundColor: PollivaColors.pureWhite,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _nearbyOnly
                            ? PollivaColors.pureWhite
                            : PollivaColors.inkIndigo,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => setState(() => _mapView = !_mapView),
                      tooltip: _mapView ? 'Show list view' : 'Show map view',
                      icon: Icon(
                        _mapView
                            ? Icons.view_list_rounded
                            : Icons.map_outlined,
                        color: PollivaColors.royalPurple,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _mapView
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFEDE9FE),
                                Color(0xFFDBEAFE),
                                Color(0xFFF5F3FF),
                              ],
                            ),
                          ),
                          child: InteractiveViewer(
                            minScale: 1.0,
                            maxScale: 3.5,
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final w = constraints.maxWidth;
                                final h = constraints.maxHeight;
                                return Stack(
                                  children: [
                                    CustomPaint(
                                      size: Size(w, h),
                                      painter: _WorldMapGridPainter(),
                                    ),
                                    for (final poll in geoPolls)
                                      if (poll.location != null)
                                        _buildMapPin(
                                          poll: poll,
                                          width: w,
                                          height: h,
                                        ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 14,
                        child: SizedBox(
                          height: 106,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: geoPolls.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final poll = geoPolls[index];
                              return _LocationPreviewPill(
                                poll: poll,
                                onTap: () => _openMarkerDetails(poll),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                    itemCount: geoPolls.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final poll = geoPolls[index];
                      final loc = poll.location!;
                      final distKm = FirestoreLocationService.distanceKm(
                        lat1: _userLat,
                        lon1: _userLng,
                        lat2: loc.latitude,
                        lon2: loc.longitude,
                      ).round();

                      return Card(
                        child: ListTile(
                          onTap: () => _openMarkerDetails(poll),
                          contentPadding: const EdgeInsets.all(14),
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _markerColorFor(poll.category),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: PollivaColors.pureWhite,
                            ),
                          ),
                          title: Text(
                            '${loc.placeName} · ${loc.region}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: PollivaColors.inkIndigo,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${poll.question}\n${poll.totalVotes} votes · $distKm km away',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: PollivaColors.mutedSlate,
                              ),
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: PollivaColors.royalPurple,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPin({
    required Poll poll,
    required double width,
    required double height,
  }) {
    final loc = poll.location!;
    final color = _markerColorFor(poll.category);
    // Equirectangular projection into padded map canvas
    final usableHeight = (height - 125).clamp(120.0, height);
    final x = ((loc.longitude + 180.0) / 360.0) * (width - 70) + 20;
    final y = ((90.0 - loc.latitude) / 180.0) * (usableHeight - 40) + 18;

    return Positioned(
      left: x.clamp(8.0, width - 90),
      top: y.clamp(8.0, usableHeight - 40),
      child: GestureDetector(
        onTap: () => _openMarkerDetails(poll),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: PollivaColors.pureWhite, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: PollivaColors.pureWhite,
                    size: 13,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${poll.totalVotes}',
                    style: const TextStyle(
                      color: PollivaColors.pureWhite,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: PollivaColors.pureWhite.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                loc.placeName.split(' ').first,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: PollivaColors.inkIndigo,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorldMapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = PollivaColors.royalPurple.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    for (var i = 1; i < 6; i++) {
      final y = size.height * (i / 6);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (var i = 1; i < 8; i++) {
      final x = size.width * (i / 8);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    final landPaint = Paint()
      ..color = PollivaColors.pureWhite.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    // Stylized regional continent silhouettes
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.12, size.height * 0.18, size.width * 0.22, size.height * 0.24),
      landPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.42, size.height * 0.14, size.width * 0.20, size.height * 0.20),
      landPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.60, size.height * 0.22, size.width * 0.28, size.height * 0.30),
      landPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LocationPreviewPill extends StatelessWidget {
  const _LocationPreviewPill({required this.poll, required this.onTap});

  final Poll poll;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final loc = poll.location;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        width: 220,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: PollivaColors.pureWhite.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PollivaColors.borderViolet),
          boxShadow: [
            BoxShadow(
              color: PollivaColors.deepViolet.withValues(alpha: 0.14),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 14,
                  color: PollivaColors.royalPurple,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    loc?.placeName ?? 'Location',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: PollivaColors.royalPurple,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Expanded(
              child: Text(
                poll.question,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: PollivaColors.inkIndigo,
                ),
              ),
            ),
            Text(
              '${poll.totalVotes} votes · Tap for results',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: PollivaColors.electricBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
