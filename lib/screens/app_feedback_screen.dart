import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/mock_backend.dart';
import '../data/localeyes_api.dart';
import '../models/app_feedback.dart';

/// "What do you think of the app?" — the other half of the evidence, next to
/// the recorded sessions.
///
/// It goes nowhere near a guide: this is a message to the people who built
/// LocalEyes, and it is read on the admin page beside the account that wrote
/// it. The stars are optional on purpose — somebody with a defect to report
/// should not have to score the app first.
class AppFeedbackScreen extends StatefulWidget {
  const AppFeedbackScreen({super.key});

  @override
  State<AppFeedbackScreen> createState() => _AppFeedbackScreenState();
}

class _AppFeedbackScreenState extends State<AppFeedbackScreen> {
  final LocalEyesApi _api = LocalEyesApi();
  final TextEditingController _text = TextEditingController();

  List<AppFeedback>? _sent;
  int? _rating;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final List<AppFeedback> sent = await _api.fetchMyAppFeedback();
      if (!mounted) return;
      setState(() => _sent = sent);
    } on ApiException {
      // The form is the point; a failed history should not block writing.
      if (mounted) setState(() => _sent = const <AppFeedback>[]);
    }
  }

  Future<void> _send() async {
    final String text = _text.text.trim();
    if (text.length < 2 || _sending) return;

    setState(() => _sending = true);
    try {
      final AppFeedback sent = await _api.sendAppFeedback(
        text: text,
        rating: _rating,
      );
      if (!mounted) return;
      setState(() {
        _sent = <AppFeedback>[sent, ...?_sent];
        _sending = false;
        _rating = null;
        _text.clear();
      });
      _say('Thank you — the team reads every one of these.');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      _say(error.message);
    }
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final List<AppFeedback> sent = _sent ?? const <AppFeedback>[];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: const Text('About the app'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              Text('Tell us what you think', style: text.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'What works, what is confusing, what is missing. This goes to '
                'the team, not to a guide.',
                style: text.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              _Stars(
                rating: _rating,
                onPick: (int value) => setState(
                  () => _rating = _rating == value ? null : value,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _text,
                minLines: 4,
                maxLines: 8,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                // The same filled box the tour editor uses, so the box you
                // write in looks like a box.
                decoration: InputDecoration(
                  labelText: 'What would you tell us?',
                  hintText: 'I could not find where to…',
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: context.palette.surfaceHigh,
                  border: const OutlineInputBorder(
                    borderRadius: AppRadius.cardAll,
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: AppRadius.cardAll,
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadius.cardAll,
                    borderSide: BorderSide(color: context.palette.brand),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _sending ? null : _send,
                  child: Text(_sending ? 'Sending…' : 'Send to the team'),
                ),
              ),
              if (sent.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                Text('What you have sent', style: text.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                for (final AppFeedback entry in sent)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _SentCard(entry: entry),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Five taps, and tapping the chosen one again clears the score — the rating
/// is optional and has to stay that way after a stray tap.
class _Stars extends StatelessWidget {
  const _Stars({required this.rating, required this.onPick});

  final int? rating;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int star = 1; star <= 5; star++)
          IconButton(
            onPressed: () => onPick(star),
            tooltip: '$star',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            icon: Icon(
              (rating ?? 0) >= star
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              color: (rating ?? 0) >= star
                  ? context.palette.brandDeep
                  : context.palette.inkMuted,
            ),
          ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            rating == null ? 'Stars are optional' : '$rating of 5',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _SentCard extends StatelessWidget {
  const _SentCard({required this.entry});

  final AppFeedback entry;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.palette.surfaceHigh,
        borderRadius: AppRadius.cardAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (entry.rating != null) ...<Widget>[
                for (int star = 1; star <= entry.rating!; star++)
                  Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: context.palette.brandDeep,
                  ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(_when(entry.createdAt), style: text.bodySmall),
            ],
          ),
          const SizedBox(height: 2),
          Text(entry.text, style: text.bodyMedium),
        ],
      ),
    );
  }

  static String _when(DateTime at) {
    final String day = at.day.toString().padLeft(2, '0');
    final String month = at.month.toString().padLeft(2, '0');
    final String hour = at.hour.toString().padLeft(2, '0');
    final String minute = at.minute.toString().padLeft(2, '0');
    return '$day.$month.${at.year} · $hour:$minute';
  }
}
