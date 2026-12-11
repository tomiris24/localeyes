import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../widgets/tour_photo.dart';
import '../data/mock_backend.dart';
import '../models/tour.dart';
import '../providers/auth_controller.dart';
import '../providers/data_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import 'tour_detail_screen.dart';
import 'tour_editor_screen.dart';

/// A guide's own tours: publish one, change one, take one down.
///
/// Only tours this account published are here. The demo tours that came with
/// the database belong to nobody, and the server refuses to edit them — so
/// they are not shown as if they could be.
class MyToursScreen extends StatelessWidget {
  const MyToursScreen({super.key});

  Future<void> _openEditor(BuildContext context, {Tour? tour}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<Tour>(
        builder: (BuildContext context) => TourEditorScreen(tour: tour),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Tour tour) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Take this tour down?'),
        content: Text(
          '"${tour.title}" disappears from the feed. Bookings already made '
          'are not affected.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Take it down'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<DataStore>().deleteTour(tour.id);
      messenger.showSnackBar(
        SnackBar(content: Text('${tour.title} is no longer listed')),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final DataStore store = context.watch<DataStore>();
    final String accountId = context.watch<AuthController>().account?.id ?? '';
    final List<Tour> tours = store.toursOwnedBy(accountId);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: const Text('My tours'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        backgroundColor: context.palette.brandDeep,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New tour'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: tours.isEmpty
              ? EmptyState(
                  icon: Icons.hiking_rounded,
                  title: 'No tours yet',
                  message:
                      'Publish the first one and it shows up in the feed '
                      'straight away, with your name on it.',
                  actionLabel: 'Publish a tour',
                  onAction: () => _openEditor(context),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    96,
                  ),
                  children: <Widget>[
                    SectionHeader(
                      title: 'Published',
                      subtitle:
                          '${tours.length} ${tours.length == 1 ? "tour" : "tours"} '
                          'travellers can book',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final Tour tour in tours)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _ManagedTour(
                          tour: tour,
                          onPreview: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) =>
                                  TourDetailScreen(tour: tour),
                            ),
                          ),
                          onEdit: () => _openEditor(context, tour: tour),
                          onDelete: () => _confirmDelete(context, tour),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// One row: what the tour is, and the three things a guide does with it.
class _ManagedTour extends StatelessWidget {
  const _ManagedTour({
    required this.tour,
    required this.onPreview,
    required this.onEdit,
    required this.onDelete,
  });

  final Tour tour;
  final VoidCallback onPreview;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      clipBehavior: Clip.antiAlias,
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
              SizedBox(
                width: 96,
                height: 96,
                child: tour.image.isEmpty
                    ? ColoredBox(color: context.palette.surfaceHigh)
                    : TourPhoto(image: tour.image),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        tour.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${tour.category} · \$${tour.pricePerPerson.toStringAsFixed(0)} '
                        'per person · ${tour.availableDates.length} '
                        '${tour.availableDates.length == 1 ? "date" : "dates"}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 1),
          Row(
            children: <Widget>[
              Expanded(
                child: TextButton.icon(
                  onPressed: onPreview,
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('Preview'),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: onDelete,
                  style: TextButton.styleFrom(
                    foregroundColor: context.palette.error,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
