import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../data/mock_backend.dart';
import '../data/localeyes_api.dart';
import '../models/booking.dart';
import '../providers/data_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/tag_chip.dart';

/// Booking requests, from either side.
///
/// A traveller opens it to see what they asked for and whether the guide
/// said yes; a guide opens the same screen on their own tours and answers
/// there. One screen, because it is the same list read from two ends.
class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key, this.incoming = false});

  /// True for the guide's side: requests for the tours they run, with the
  /// two buttons that answer them.
  final bool incoming;

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final LocalEyesApi _api = LocalEyesApi();

  List<Booking>? _bookings;
  String? _error;
  String? _busyId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final List<Booking> bookings = widget.incoming
          ? await _api.fetchIncomingBookings()
          : await _api.fetchMyBookings();
      if (!mounted) return;
      setState(() {
        _bookings = bookings;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    }
  }

  Future<void> _answer(Booking booking, BookingStatus status) async {
    setState(() => _busyId = booking.id);
    try {
      final Booking saved = await _api.setBookingStatus(booking.id, status);
      if (!mounted) return;
      setState(() {
        _bookings = <Booking>[
          for (final Booking existing in _bookings ?? <Booking>[])
            if (existing.id == saved.id) saved else existing,
        ];
        _busyId = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _busyId = null);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  /// Calling a request off is the traveller's side of the same record the
  /// guide answers on.
  Future<void> _cancel(Booking booking) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Cancel this request?'),
        content: Text(
          '${booking.tourTitle} on ${booking.date}. The guide sees that you '
          'cancelled; you can ask again later.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel it'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;

    setState(() => _busyId = booking.id);
    try {
      final Booking cancelled = await _api.cancelBooking(booking.id);
      if (!mounted) return;
      setState(() {
        _bookings = <Booking>[
          for (final Booking existing in _bookings ?? <Booking>[])
            if (existing.id == cancelled.id) cancelled else existing,
        ];
        _busyId = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _busyId = null);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  /// The review a confirmed booking earns. It goes onto the tour, so the next
  /// traveller reads a rating that somebody actually paid for.
  Future<void> _review(Booking booking) async {
    final _ReviewDraft? draft = await showModalBottomSheet<_ReviewDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) =>
          _ReviewSheet(tourTitle: booking.tourTitle),
    );
    if (draft == null || !mounted) return;

    setState(() => _busyId = booking.id);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<DataStore>().reviewTour(
        booking.tourId,
        rating: draft.rating,
        text: draft.text,
      );
      await _load();
      if (!mounted) return;
      setState(() => _busyId = null);
      messenger.showSnackBar(
        const SnackBar(content: Text('Thanks — your review is on the tour.')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _busyId = null);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Booking>? bookings = _bookings;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Text(widget.incoming ? 'Booking requests' : 'My bookings'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: switch ((bookings, _error)) {
            (_, final String message?) => EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Could not load the list',
              message: message,
              actionLabel: 'Try again',
              onAction: _load,
            ),
            (null, _) => const Center(child: CircularProgressIndicator()),
            (final List<Booking> list, _) when list.isEmpty => EmptyState(
              icon: Icons.event_available_rounded,
              title: widget.incoming ? 'No requests yet' : 'Nothing booked yet',
              message: widget.incoming
                  ? 'When a traveller asks to join one of your tours, it '
                        'lands here and you answer it.'
                  : 'Add a tour to the cart and send the request — the guide '
                        'answers it, and you see the answer here.',
            ),
            (final List<Booking> list, _) => RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                itemCount: list.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (BuildContext context, int index) => _BookingCard(
                  booking: list[index],
                  incoming: widget.incoming,
                  busy: _busyId == list[index].id,
                  onAnswer: (BookingStatus status) =>
                      _answer(list[index], status),
                  onCancel: () => _cancel(list[index]),
                  onReview: () => _review(list[index]),
                ),
              ),
            ),
          },
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.incoming,
    required this.busy,
    required this.onAnswer,
    required this.onCancel,
    required this.onReview,
  });

  final Booking booking;
  final bool incoming;
  final bool busy;
  final ValueChanged<BookingStatus> onAnswer;
  final VoidCallback onCancel;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool pending = booking.status == BookingStatus.pending;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: context.palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: Text(booking.tourTitle, style: text.titleSmall)),
              const SizedBox(width: AppSpacing.sm),
              TagChip(
                label: booking.status.label,
                dense: true,
                tone: switch (booking.status) {
                  BookingStatus.confirmed => ChipTone.success,
                  BookingStatus.declined ||
                  BookingStatus.cancelled => ChipTone.outline,
                  BookingStatus.pending => ChipTone.soft,
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            <String>[
              if (incoming) booking.travellerName,
              if (booking.date.isNotEmpty) booking.date,
              booking.guestsLabel,
              booking.totalLabel,
            ].join(' · '),
            style: text.bodySmall,
          ),
          if (!incoming) ...<Widget>[
            if (booking.canBeReviewed || booking.canBeCancelled)
              const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                if (booking.canBeCancelled)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy ? null : onCancel,
                      child: const Text('Cancel'),
                    ),
                  ),
                if (booking.canBeCancelled && booking.canBeReviewed)
                  const SizedBox(width: AppSpacing.sm),
                if (booking.canBeReviewed)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: busy ? null : onReview,
                      child: const Text('Leave a review'),
                    ),
                  ),
              ],
            ),
            if (booking.reviewedAt != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text('You reviewed this tour', style: text.bodySmall),
              ),
          ],
          if (incoming && pending) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => onAnswer(BookingStatus.declined),
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: busy
                        ? null
                        : () => onAnswer(BookingStatus.confirmed),
                    child: const Text('Confirm'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// What the review sheet collects.
class _ReviewDraft {
  const _ReviewDraft(this.rating, this.text);

  final int rating;
  final String text;
}

/// Stars and a line about how it went.
class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.tourTitle});

  final String tourTitle;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  final TextEditingController _text = TextEditingController();

  int _rating = 5;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final String text = _text.text.trim();
    if (text.length < 10) {
      setState(() => _error = 'A line or two, so it helps the next traveller');
      return;
    }
    Navigator.of(context).pop(_ReviewDraft(_rating, text));
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('How was it?', style: text.titleLarge),
          const SizedBox(height: 2),
          Text(widget.tourTitle, style: text.bodySmall),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              for (int star = 1; star <= 5; star++)
                IconButton(
                  onPressed: () => setState(() => _rating = star),
                  icon: Icon(
                    star <= _rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: context.palette.star,
                    size: 32,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _text,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'The pace, the group, what surprised you…',
              errorText: _error,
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
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: _submit,
            child: const Text('Post the review'),
          ),
        ],
      ),
    );
  }
}
