import 'package:flutter/material.dart';

import '../models/community_decision.dart';
import '../providers/auth_store.dart';
import '../providers/decision_board_store.dart';
import '../theme/app_theme.dart';

/// Community Decision Board for voting on local problems, public facilities,
/// community events, and improvement suggestions.
class DecisionBoardScreen extends StatelessWidget {
  const DecisionBoardScreen({
    super.key,
    required this.boardStore,
    this.authStore,
  });

  final DecisionBoardStore boardStore;
  final AuthStore? authStore;

  Future<void> _openProposeSheet(BuildContext context) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final locationController = TextEditingController();
    var selectedTopic = DecisionTopic.localProblem;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PollivaColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final topics = DecisionTopic.values
                .where((t) => t != DecisionTopic.all)
                .toList();

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Submit Community Proposal',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: PollivaColors.inkIndigo,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: topics.map((topic) {
                        final selected = selectedTopic == topic;
                        return ChoiceChip(
                          selected: selected,
                          onSelected: (_) =>
                              setSheetState(() => selectedTopic = topic),
                          label: Text(topic.label),
                          showCheckmark: false,
                          selectedColor: PollivaColors.royalPurple,
                          backgroundColor: PollivaColors.mistViolet,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? PollivaColors.pureWhite
                                : PollivaColors.inkIndigo,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Proposal Title',
                        hintText: 'e.g. Repair park benches near Lake Walk',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Details & Impact',
                        hintText: 'Explain why this matters to the community...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location / Area',
                        hintText: 'e.g. Ward 4, Central Park',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    const SizedBox(height: 18),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: PollivaColors.brandGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: FilledButton(
                        onPressed: () {
                          if (titleController.text.trim().length < 4) return;
                          final isAnon = authStore?.anonymousMode ?? false;
                          final user = authStore?.currentUser;
                          boardStore.addProposal(
                            title: titleController.text,
                            description: descController.text,
                            topic: selectedTopic,
                            locationLabel: locationController.text,
                            authorName:
                                isAnon ? 'Anonymous' : (user?.name ?? 'You'),
                          );
                          Navigator.pop(sheetContext);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: PollivaColors.pureWhite,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'Publish to Decision Board',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    descController.dispose();
    locationController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: boardStore,
      builder: (context, _) {
        final items = boardStore.filteredDecisions;
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Community Decision Board',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton.icon(
                  onPressed: () => _openProposeSheet(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: PollivaColors.royalPurple,
                    foregroundColor: PollivaColors.pureWhite,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Propose'),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: DecisionTopic.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final topic = DecisionTopic.values[index];
                    final selected = boardStore.selectedTopic == topic;
                    return ChoiceChip(
                      selected: selected,
                      onSelected: (_) => boardStore.setTopic(topic),
                      avatar: Icon(
                        topic.icon,
                        size: 16,
                        color: selected
                            ? PollivaColors.pureWhite
                            : PollivaColors.royalPurple,
                      ),
                      label: Text(topic.label),
                      showCheckmark: false,
                      selectedColor: PollivaColors.royalPurple,
                      backgroundColor: PollivaColors.pureWhite,
                      side: BorderSide(
                        color: selected
                            ? PollivaColors.royalPurple
                            : PollivaColors.borderViolet,
                      ),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? PollivaColors.pureWhite
                            : PollivaColors.inkIndigo,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              for (final decision in items) ...[
                _DecisionCard(
                  decision: decision,
                  onVote: (vote) => boardStore.castVote(decision.id, vote),
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({
    required this.decision,
    required this.onVote,
  });

  final CommunityDecision decision;
  final ValueChanged<DecisionVote> onVote;

  @override
  Widget build(BuildContext context) {
    final supportPct = (decision.supportRatio * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: PollivaColors.softViolet,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        decision.topic.icon,
                        size: 13,
                        color: PollivaColors.royalPurple,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        decision.topic.label,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: PollivaColors.royalPurple,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    decision.statusLabel,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: PollivaColors.electricBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              decision.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: PollivaColors.inkIndigo,
                height: 1.3,
              ),
            ),
            if (decision.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                decision.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: PollivaColors.mutedSlate,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: PollivaColors.mutedSlate,
                ),
                const SizedBox(width: 4),
                Text(
                  '${decision.locationLabel} · by ${decision.authorName}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: PollivaColors.mutedSlate,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  '$supportPct% Support',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: PollivaColors.royalPurple,
                  ),
                ),
                const Spacer(),
                Text(
                  '${decision.totalVotes} votes',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: PollivaColors.mutedSlate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: decision.supportRatio,
                minHeight: 8,
                backgroundColor: PollivaColors.softViolet,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  PollivaColors.royalPurple,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => onVote(DecisionVote.support),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: decision.myVote == DecisionVote.support
                          ? PollivaColors.royalPurple
                          : PollivaColors.pureWhite,
                      foregroundColor: decision.myVote == DecisionVote.support
                          ? PollivaColors.pureWhite
                          : PollivaColors.royalPurple,
                      side: const BorderSide(color: PollivaColors.royalPurple),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.thumb_up_outlined, size: 16),
                    label: Text('Support (${decision.supportVotes})'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => onVote(DecisionVote.oppose),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: decision.myVote == DecisionVote.oppose
                          ? PollivaColors.electricBlue
                          : PollivaColors.pureWhite,
                      foregroundColor: decision.myVote == DecisionVote.oppose
                          ? PollivaColors.pureWhite
                          : PollivaColors.electricBlue,
                      side: const BorderSide(color: PollivaColors.electricBlue),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.thumb_down_outlined, size: 16),
                    label: Text('Revise (${decision.opposeVotes})'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
