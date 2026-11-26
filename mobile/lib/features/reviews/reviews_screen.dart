import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error_text.dart';
import '../../core/theme/brand.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/page.dart';
import '../auth/presentation/auth_scaffold.dart';
import 'reviews.dart';

class ReviewsScreen extends ConsumerWidget {
  const ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppPage(
      title: l10n.reviewsTitle,
      onRefresh: () => ref.refresh(myReviewsProvider.future),
      children: asyncChildren<MyReviews>(context, ref.watch(myReviewsProvider), onRetry: () => ref.invalidate(myReviewsProvider), builder: (r) => [
            if (r.pending.isEmpty && r.submitted.isEmpty) EmptyState(icon: Icons.reviews_outlined, message: l10n.reviewsEmpty),
            if (r.pending.isNotEmpty) ...[
              Text(l10n.reviewsPending, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final p in r.pending)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(p.name),
                    subtitle: p.city == null ? null : Text(p.city!),
                    trailing: FilledButton(
                      key: Key('review-${p.accommodationId}'),
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 38)),
                      onPressed: () => showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => _ReviewSheet(p)),
                      child: Text(l10n.reviewsWrite),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
            if (r.submitted.isNotEmpty) ...[
              Text(l10n.reviewsMine, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final s in r.submitted)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.place, style: theme.textTheme.titleMedium),
                      Stars(rating: s.rating),
                      Text(s.comment),
                      if (s.hostReply != null) Container(margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Brand.surfaceMuted, borderRadius: BorderRadius.circular(12)), child: Text('${l10n.reviewsHostReply} ${s.hostReply!}')),
                    ]),
                  ),
                ),
            ],
          ]),
    );
  }
}

class Stars extends StatelessWidget {
  const Stars({super.key, required this.rating, this.onChanged});

  final int rating;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 1; i <= 5; i++)
          onChanged == null
              ? Icon(i <= rating ? Icons.star_rounded : Icons.star_border_rounded, size: 18, color: const Color(0xFFF5A623))
              : IconButton(
                  key: Key('star-$i'),
                  tooltip: '$i / 5',
                  onPressed: () => onChanged!(i),
                  icon: Icon(i <= rating ? Icons.star_rounded : Icons.star_border_rounded, size: 36, color: const Color(0xFFF5A623)),
                ),
      ]);
}

class _ReviewSheet extends ConsumerStatefulWidget {
  const _ReviewSheet(this.stay);

  final PendingReview stay;

  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  int _rating = 0;
  final _comment = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    if (_rating == 0 || _comment.text.trim().isEmpty) {
      setState(() => _error = l10n.reviewsIncomplete);

      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(reviewRepositoryProvider).submit(widget.stay.accommodationId, _rating, _comment.text.trim());
      ref.invalidate(myReviewsProvider);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text(l10n.reviewsThanks)));
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorText(e, l10n);
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.stay.name, style: Theme.of(context).textTheme.titleLarge),
          Center(child: Stars(rating: _rating, onChanged: (v) => setState(() => _rating = v))),
          if (_error != null) AuthErrorBanner(_error!),
          TextField(key: const Key('review-comment'), controller: _comment, minLines: 3, maxLines: 6, maxLength: 1000, decoration: InputDecoration(hintText: l10n.reviewsHint)),
          const SizedBox(height: 8),
          FilledButton(key: const Key('review-send'), onPressed: _busy ? null : _send, child: Text(_busy ? l10n.saving : l10n.reviewsSend)),
        ]),
      ),
    );
  }
}
