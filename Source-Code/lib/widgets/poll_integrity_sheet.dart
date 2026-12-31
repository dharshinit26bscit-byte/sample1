import 'package:flutter/material.dart';

import '../providers/poll_store.dart';
import '../theme/app_theme.dart';

/// Opens the Poll Integrity & Vote Verification sheet for [pollId].
Future<void> showPollIntegritySheet(
  BuildContext context, {
  required PollStore store,
  required String pollId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PollivaColors.pureWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final poll = store.allPolls.firstWhere(
            (p) => p.id == pollId,
            orElse: () => store.allPolls.first,
          );
          final report = store.reliabilityFor(poll);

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
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: PollivaColors.brandGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.verified_user_rounded,
                          color: PollivaColors.pureWhite,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Poll Integrity & Verification',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: PollivaColors.inkIndigo,
                              ),
                            ),
                            Text(
                              report.statusLabel,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: report.isFlagged
                                    ? const Color(0xFFB91C1C)
                                    : PollivaColors.electricBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: PollivaColors.softViolet,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${report.reliabilityScore}% Reliable',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: PollivaColors.royalPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: PollivaColors.iceWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: PollivaColors.borderViolet),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Duplicate Votes Blocked',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: PollivaColors.inkIndigo,
                              ),
                            ),
                            Text(
                              '${report.duplicateAttemptsBlocked}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: PollivaColors.royalPurple,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Rapid-Burst Alerts',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: PollivaColors.inkIndigo,
                              ),
                            ),
                            Text(
                              '${report.rapidBurstEvents}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: PollivaColors.electricBlue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Verification Findings',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: PollivaColors.inkIndigo,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final finding in report.findings) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: PollivaColors.royalPurple,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            finding,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: PollivaColors.mutedSlate,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      store.recordVerifiedVoteOrBlockDuplicate(
                        poll.id,
                        voterKey: 'test_duplicate_fp',
                      );
                      store.recordVerifiedVoteOrBlockDuplicate(
                        poll.id,
                        voterKey: 'test_duplicate_fp',
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PollivaColors.royalPurple,
                      side: const BorderSide(color: PollivaColors.borderViolet),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.security_rounded, size: 18),
                    label: const Text('Run Duplicate Vote Guard Check'),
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
