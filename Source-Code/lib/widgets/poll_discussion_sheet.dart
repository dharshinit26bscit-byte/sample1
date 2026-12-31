import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../providers/auth_store.dart';
import '../providers/poll_store.dart';
import '../theme/app_theme.dart';

/// Opens the interactive Discussion & Results section for [pollId].
Future<void> showPollDiscussionSheet(
  BuildContext context, {
  required PollStore store,
  required String pollId,
  AuthStore? authStore,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PollivaColors.pureWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return _PollDiscussionSheet(
        store: store,
        pollId: pollId,
        authStore: authStore,
      );
    },
  );
}

class _PollDiscussionSheet extends StatefulWidget {
  const _PollDiscussionSheet({
    required this.store,
    required this.pollId,
    this.authStore,
  });

  final PollStore store;
  final String pollId;
  final AuthStore? authStore;

  @override
  State<_PollDiscussionSheet> createState() => _PollDiscussionSheetState();
}

class _PollDiscussionSheetState extends State<_PollDiscussionSheet> {
  final _commentController = TextEditingController();
  String? _replyingToId;
  String? _replyingToHandle;
  String? _sharedOptionLabel;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final isAnon = widget.authStore?.anonymousMode ?? false;
    final user = widget.authStore?.currentUser;
    final authorName = isAnon ? 'Anonymous' : (user?.name ?? 'You');
    final authorHandle = isAnon ? '@hidden' : (user?.handle ?? '@you');

    if (_replyingToId != null) {
      widget.store.addReply(
        pollId: widget.pollId,
        parentCommentId: _replyingToId!,
        text: text,
        sharedOptionLabel: _sharedOptionLabel,
        authorName: authorName,
        authorHandle: authorHandle,
      );
    } else {
      widget.store.addComment(
        pollId: widget.pollId,
        text: text,
        sharedOptionLabel: _sharedOptionLabel,
        authorName: authorName,
        authorHandle: authorHandle,
      );
    }

    _commentController.clear();
    setState(() {
      _replyingToId = null;
      _replyingToHandle = null;
      _sharedOptionLabel = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final poll = widget.store.allPolls.firstWhere(
          (p) => p.id == widget.pollId,
          orElse: () => widget.store.allPolls.first,
        );
        final leading = poll.leadingOption;
        final leadingPct = leading != null && poll.totalVotes > 0
            ? (poll.percentageFor(leading) * 100).round()
            : 0;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: DraggableScrollableSheet(
            initialChildSize: 0.82,
            minChildSize: 0.55,
            maxChildSize: 0.95,
            expand: false,
            builder: (context, scrollController) {
              return Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: PollivaColors.borderViolet,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.forum_outlined,
                          color: PollivaColors.royalPurple,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Discussion (${poll.totalCommentCount})',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: PollivaColors.inkIndigo,
                            ),
                          ),
                        ),
                        Text(
                          '${poll.consensusScore}% Consensus',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: PollivaColors.electricBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: PollivaColors.softSurfaceGradient,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: PollivaColors.borderViolet),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            poll.question,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: PollivaColors.inkIndigo,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            poll.totalVotes == 0
                                ? 'No votes yet — share your perspective below.'
                                : 'Leading result: "${leading?.label ?? ''}" ($leadingPct% of ${poll.totalVotes} votes)',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: PollivaColors.royalPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: poll.comments.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 36,
                                    color: PollivaColors.royalPurple,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Start the discussion',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: PollivaColors.inkIndigo,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Share your option or comment on the poll results.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: PollivaColors.mutedSlate,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                            itemCount: poll.comments.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 14),
                            itemBuilder: (context, index) {
                              final comment = poll.comments[index];
                              return _CommentThreadTile(
                                comment: comment,
                                onLike: (id) => widget.store.toggleCommentLike(
                                  pollId: poll.id,
                                  commentId: id,
                                ),
                                onHelpful: (id) =>
                                    widget.store.toggleCommentHelpful(
                                  pollId: poll.id,
                                  commentId: id,
                                ),
                                onReply: () {
                                  setState(() {
                                    _replyingToId = comment.id;
                                    _replyingToHandle = comment.authorHandle;
                                  });
                                },
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    decoration: const BoxDecoration(
                      color: PollivaColors.iceWhite,
                      border: Border(
                        top: BorderSide(color: PollivaColors.borderViolet),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_replyingToHandle != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Text(
                                  'Replying to $_replyingToHandle',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: PollivaColors.royalPurple,
                                  ),
                                ),
                                const Spacer(),
                                GestureDetector(
                                  onTap: () => setState(() {
                                    _replyingToId = null;
                                    _replyingToHandle = null;
                                  }),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: PollivaColors.mutedSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        SizedBox(
                          height: 32,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              const Center(
                                child: Text(
                                  'Share option: ',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: PollivaColors.mutedSlate,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              for (final opt in poll.options) ...[
                                ChoiceChip(
                                  selected: _sharedOptionLabel == opt.label,
                                  onSelected: (selected) {
                                    setState(() {
                                      _sharedOptionLabel =
                                          selected ? opt.label : null;
                                    });
                                  },
                                  label: Text(opt.label),
                                  showCheckmark: false,
                                  visualDensity: VisualDensity.compact,
                                  selectedColor: PollivaColors.electricBlue,
                                  backgroundColor: PollivaColors.pureWhite,
                                  labelStyle: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _sharedOptionLabel == opt.label
                                        ? PollivaColors.pureWhite
                                        : PollivaColors.inkIndigo,
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _commentController,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: InputDecoration(
                                  hintText: _replyingToHandle != null
                                      ? 'Write a reply...'
                                      : 'Discuss results or share your view...',
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: PollivaColors.brandGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: IconButton(
                                onPressed: _send,
                                tooltip: 'Post comment',
                                icon: const Icon(
                                  Icons.send_rounded,
                                  color: PollivaColors.pureWhite,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _CommentThreadTile extends StatelessWidget {
  const _CommentThreadTile({
    required this.comment,
    required this.onLike,
    required this.onHelpful,
    required this.onReply,
  });

  final PollComment comment;
  final ValueChanged<String> onLike;
  final ValueChanged<String> onHelpful;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SingleCommentBubble(
          comment: comment,
          onLike: () => onLike(comment.id),
          onHelpful: () => onHelpful(comment.id),
          onReply: onReply,
        ),
        if (comment.replies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 22, top: 8),
            child: Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: PollivaColors.borderViolet,
                    width: 2,
                  ),
                ),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < comment.replies.length; i++) ...[
                    _SingleCommentBubble(
                      comment: comment.replies[i],
                      onLike: () => onLike(comment.replies[i].id),
                      onHelpful: () => onHelpful(comment.replies[i].id),
                      onReply: null,
                    ),
                    if (i < comment.replies.length - 1)
                      const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SingleCommentBubble extends StatelessWidget {
  const _SingleCommentBubble({
    required this.comment,
    required this.onLike,
    required this.onHelpful,
    required this.onReply,
  });

  final PollComment comment;
  final VoidCallback onLike;
  final VoidCallback onHelpful;
  final VoidCallback? onReply;

  @override
  Widget build(BuildContext context) {
    final initial = comment.authorName.isNotEmpty
        ? comment.authorName[0].toUpperCase()
        : 'P';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PollivaColors.iceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PollivaColors.borderViolet),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: PollivaColors.royalPurple,
                foregroundColor: PollivaColors.pureWhite,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${comment.authorName} · ${comment.authorHandle}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: PollivaColors.inkIndigo,
                  ),
                ),
              ),
              Text(
                comment.timeAgo,
                style: const TextStyle(
                  fontSize: 11,
                  color: PollivaColors.mutedSlate,
                ),
              ),
            ],
          ),
          if (comment.sharedOptionLabel != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: PollivaColors.softViolet,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Shared option: ${comment.sharedOptionLabel}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: PollivaColors.royalPurple,
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            comment.text,
            style: const TextStyle(
              fontSize: 13.5,
              color: PollivaColors.inkIndigo,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              InkWell(
                onTap: onLike,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        comment.isLiked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 15,
                        color: comment.isLiked
                            ? PollivaColors.royalPurple
                            : PollivaColors.mutedSlate,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${comment.likes}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: PollivaColors.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: onHelpful,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        comment.isHelpful
                            ? Icons.volunteer_activism_rounded
                            : Icons.volunteer_activism_outlined,
                        size: 15,
                        color: comment.isHelpful
                            ? PollivaColors.electricBlue
                            : PollivaColors.mutedSlate,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Helpful (${comment.helpfulCount})',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: comment.isHelpful
                              ? PollivaColors.electricBlue
                              : PollivaColors.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (onReply != null) ...[
                const SizedBox(width: 12),
                InkWell(
                  onTap: onReply,
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text(
                      'Reply',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: PollivaColors.electricBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
