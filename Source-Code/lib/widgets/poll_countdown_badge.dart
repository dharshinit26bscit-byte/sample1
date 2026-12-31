import 'dart:async';

import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../theme/app_theme.dart';

/// Displays a live ticking countdown timer for [poll] and notifies [onExpired]
/// the moment the deadline expires.
class PollCountdownBadge extends StatefulWidget {
  const PollCountdownBadge({
    super.key,
    required this.poll,
    this.onExpired,
    this.onLightBackground = true,
  });

  final Poll poll;
  final VoidCallback? onExpired;
  final bool onLightBackground;

  @override
  State<PollCountdownBadge> createState() => _PollCountdownBadgeState();
}

class _PollCountdownBadgeState extends State<PollCountdownBadge> {
  Timer? _timer;
  bool _notifiedExpired = false;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant PollCountdownBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.poll.deadline != widget.poll.deadline) {
      _notifiedExpired = false;
      _syncTimer();
    }
  }

  void _syncTimer() {
    _timer?.cancel();
    if (widget.poll.deadline == null || widget.poll.isClosed) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (widget.poll.isClosed && !_notifiedExpired) {
        _notifiedExpired = true;
        _timer?.cancel();
        widget.onExpired?.call();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final closed = widget.poll.isClosed;
    final label = closed
        ? 'Voting Closed'
        : widget.poll.formatCountdown();

    if (!widget.onLightBackground) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: PollivaColors.pureWhite.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              closed ? Icons.lock_clock_rounded : Icons.timer_outlined,
              size: 13,
              color: PollivaColors.pureWhite,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: PollivaColors.pureWhite,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: closed ? const Color(0xFFFEE2E2) : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: closed ? const Color(0xFFFECACA) : const Color(0xFFBFDBFE),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            closed ? Icons.lock_clock_rounded : Icons.timer_outlined,
            size: 13,
            color: closed
                ? const Color(0xFFB91C1C)
                : PollivaColors.electricBlue,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: closed
                  ? const Color(0xFFB91C1C)
                  : PollivaColors.electricBlue,
            ),
          ),
        ],
      ),
    );
  }
}
