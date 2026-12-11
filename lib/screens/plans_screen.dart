import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../data/mock_backend.dart';
import '../data/localeyes_api.dart';
import '../models/account.dart';
import '../models/plan_offer.dart';
import '../providers/auth_controller.dart';
import '../widgets/tag_chip.dart';

/// What a guide pays for, and how they pay for it.
///
/// Card payments need a registered business and an acquiring contract, so
/// the money moves by transfer outside the app. This screen is honest about
/// that: it shows where to send it, and "I have paid" opens a request that
/// somebody matches against the transfer before anything changes.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  final LocalEyesApi _api = LocalEyesApi();

  PlanCatalog? _catalog;
  PlanRequest? _request;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final PlanCatalog catalog = await _api.fetchPlans();
      final PlanRequest? request = await _api.fetchMyPlanRequest();
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
        _request = request;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Account? get _account => AuthController.instance.account;

  AccountPlan get _current => _account?.plan ?? AccountPlan.free;

  /// The same tier can be paid for again in its last week, or any time after
  /// it has run out — the server refuses it before that, so the button
  /// appears exactly when the money is due.
  bool get _renewable {
    final DateTime? until = _account?.planUntil;
    if (!_current.isPaid || until == null) return false;
    return until.isBefore(DateTime.now().add(const Duration(days: 7)));
  }

  /// A request only blocks the buttons while it is still being checked.
  bool get _waiting => _request?.status == PlanRequestStatus.pending;

  Future<void> _claimPaid(PlanOffer offer) async {
    final String? note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) => _PaidSheet(
        offer: offer,
        instructions: _catalog?.paymentInstructions ?? '',
        email: _account?.email ?? '',
      ),
    );
    if (note == null || !mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final PlanRequest sent = await _api.requestPlan(
        plan: offer.plan,
        note: note,
      );
      if (!mounted) return;
      setState(() => _request = sent);
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Thank you — we will check the transfer and switch you over.',
          ),
        ),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plans')),
      body: switch ((_loading, _error)) {
        (true, _) => const Center(child: CircularProgressIndicator()),
        (_, final String message?) => _Retry(message: message, onRetry: _load),
        _ => _list(context),
      },
    );
  }

  Widget _list(BuildContext context) {
    final List<PlanOffer> offers = _catalog?.plans ?? const <PlanOffer>[];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        Text(
          'You are charged when you earn',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Listing is always free. A paid tier buys down what we keep from '
          'each confirmed booking.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (_request != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          _RequestBanner(request: _request!),
        ],
        const SizedBox(height: AppSpacing.lg),
        for (final PlanOffer offer in offers) ...<Widget>[
          _PlanCard(
            offer: offer,
            isCurrent: offer.plan == _current,
            status: offer.plan == _current ? _account?.planStatusLine : null,
            isRenewal: offer.plan == _current,
            // Nothing to do on the free tier, while a claim is being checked,
            // or on the tier you are on until its period is nearly over.
            onPaid: offer.isFree || _waiting ||
                    (offer.plan == _current && !_renewable)
                ? null
                : () => _claimPaid(offer),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Card payments inside the app are not live yet — that needs a '
          'registered business and an acquiring contract. Until then a '
          'transfer and this screen do the same job.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.offer,
    required this.isCurrent,
    required this.onPaid,
    this.status,
    this.isRenewal = false,
  });

  final PlanOffer offer;
  final bool isCurrent;
  final VoidCallback? onPaid;

  /// When this is the tier the guide is on: how long it runs for.
  final String? status;

  /// Paying again for the tier already held, rather than moving to a new one.
  final bool isRenewal;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(
          color: isCurrent ? context.palette.brand : context.palette.line,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(offer.name, style: text.titleSmall)),
              if (isCurrent)
                const TagChip(
                  label: 'Your plan',
                  tone: ChipTone.success,
                  dense: true,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(offer.priceLabel, style: text.titleMedium),
          if (status != null)
            Text(status!, style: text.bodySmall),
          Text(
            '${offer.takeRate.toStringAsFixed(0)}% of each confirmed booking',
            style: text.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(offer.summary, style: text.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final String feature in offer.features)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.check_rounded, size: 16),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(feature, style: text.bodySmall)),
                ],
              ),
            ),
          if (onPaid != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onPaid,
                child: Text(
                  isRenewal
                      ? 'I have paid for another month'
                      : 'I have paid for ${offer.name}',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Where the transfer goes, and what we need to find it afterwards.
class _PaidSheet extends StatefulWidget {
  const _PaidSheet({
    required this.offer,
    required this.instructions,
    required this.email,
  });

  final PlanOffer offer;
  final String instructions;

  /// The account's email. Money arrives as a transfer with no account id on
  /// it, so this is what matches a payment to a person — which is the reason
  /// we ask for an email at all.
  final String email;

  @override
  State<_PaidSheet> createState() => _PaidSheetState();
}

class _PaidSheetState extends State<_PaidSheet> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '${widget.offer.name} — ${widget.offer.priceLabel}',
            style: text.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            widget.instructions.isEmpty
                ? 'Get in touch and we will send you the transfer details.'
                : widget.instructions,
            style: text.bodyMedium,
          ),
          if (widget.email.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.palette.surfaceHigh,
                borderRadius: AppRadius.cardAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Put this in the transfer comment', style: text.bodySmall),
                  const SizedBox(height: 2),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(widget.email, style: text.titleSmall),
                      ),
                      IconButton(
                        tooltip: 'Copy',
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: widget.email),
                          );
                          ScaffoldMessenger.of(context)
                            ..clearSnackBars()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text('Email copied'),
                              ),
                            );
                        },
                      ),
                    ],
                  ),
                  Text(
                    'It is how we find your payment: a transfer carries no '
                    'account id, your email does.',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            'One month. Nothing renews by itself — when it runs out you are '
            'back on Listed until you pay again.',
            style: text.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'How can we find your payment?',
              hintText: 'Last 4 digits of the sending number, and the time',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_note.text.trim()),
              child: const Text('Send for checking'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Nothing changes until we have found the transfer.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _RequestBanner extends StatelessWidget {
  const _RequestBanner({required this.request});

  final PlanRequest request;

  @override
  Widget build(BuildContext context) {
    final bool pending = request.status == PlanRequestStatus.pending;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.palette.surfaceHigh,
        borderRadius: AppRadius.cardAll,
      ),
      child: Row(
        children: <Widget>[
          Icon(
            pending ? Icons.hourglass_top_rounded : Icons.info_outline_rounded,
            size: 18,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '${request.plan.label}: ${request.status.label.toLowerCase()}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}
