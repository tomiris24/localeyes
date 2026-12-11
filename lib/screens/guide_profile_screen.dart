import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/guide.dart';
import '../models/tour.dart';
import '../providers/app_state.dart';
import '../providers/data_store.dart';
import '../widgets/avatar_circle.dart';
import '../widgets/empty_state.dart';
import '../widgets/rating_stars.dart';
import '../widgets/section_header.dart';
import '../widgets/tag_chip.dart';
import '../widgets/tour_card.dart';
import 'tour_detail_screen.dart';

/// A guide, and everything they run.
///
/// The same screen serves two readers: a traveller who tapped the guide on a
/// tour, and the guide themselves looking at their own account — "this is
/// what a traveller sees". That is deliberate: a guide account is not a
/// different app, it is the same profile seen from the other side.
class GuideProfileScreen extends StatelessWidget {
  const GuideProfileScreen({super.key, required this.guide, this.isMe = false});

  final Guide guide;

  /// True when the signed-in account is this guide: the title says "My public
  /// profile" and the empty state speaks to them rather than about them.
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final AppState app = context.watch<AppState>();
    final TextTheme text = Theme.of(context).textTheme;
    final List<Tour> tours = DataStore.instance.tours
        .where(
          (Tour tour) => tour.guide.id == guide.id || tour.isOwnedBy(guide.id),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Text(isMe ? 'My public profile' : guide.name),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: <Widget>[
              _header(context, text),
              const SizedBox(height: AppSpacing.xl),
              if (guide.bio.isNotEmpty) ...<Widget>[
                SectionHeader(title: isMe ? 'Your story' : 'About'),
                const SizedBox(height: AppSpacing.sm),
                Text(guide.bio, style: text.bodyLarge),
                const SizedBox(height: AppSpacing.xl),
              ],
              SectionHeader(
                title: isMe ? 'Your tours' : 'Tours by ${_firstName()}',
                subtitle: tours.isEmpty
                    ? null
                    : '${tours.length} ${tours.length == 1 ? "tour" : "tours"} '
                          'on LocalEyes',
              ),
              const SizedBox(height: AppSpacing.md),
              if (tours.isEmpty)
                SizedBox(
                  height: 260,
                  child: EmptyState(
                    icon: Icons.hiking_rounded,
                    title: isMe ? 'No tours yet' : 'Nothing published yet',
                    message: isMe
                        ? 'Your tours show up here once the first one is '
                              'published. Travellers see this page exactly as '
                              'you do now.'
                        : 'This guide has no tours on LocalEyes at the '
                              'moment.',
                  ),
                )
              else
                for (final Tour tour in tours)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: TourCard(
                      tour: tour,
                      isSaved: app.isSaved(tour.id),
                      onToggleSaved: () => app.toggleSaved(tour.id),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              TourDetailScreen(tour: tour),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, TextTheme text) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: context.palette.line),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              AvatarCircle(
                initials: guide.initials,
                size: 60,
                isVerified: guide.isVerified,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      guide.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: <Widget>[
                        const TagChip(
                          label: 'Guide',
                          icon: Icons.badge_outlined,
                          dense: true,
                        ),
                        if (guide.isVerified)
                          const TagChip(
                            label: 'ID verified',
                            icon: Icons.verified_user_outlined,
                            tone: ChipTone.success,
                            dense: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              _Stat(value: '${guide.tourCount}', label: 'Tours run'),
              _Stat(
                value: '${guide.yearsOfExperience}',
                label: guide.yearsOfExperience == 1 ? 'Year' : 'Years',
              ),
              _Stat(
                value: guide.rating == 0
                    ? '—'
                    : guide.rating.toStringAsFixed(1),
                label: 'Rating',
              ),
            ],
          ),
          if (guide.languages.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                for (final String language in guide.languages)
                  TagChip(label: language, dense: true),
              ],
            ),
          ],
          if (guide.responseTime.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Icon(
                  Icons.schedule_rounded,
                  size: 15,
                  color: context.palette.inkMuted,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(guide.responseTime, style: text.bodySmall),
                ),
                if (guide.rating > 0) RatingStars(rating: guide.rating),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _firstName() => guide.name.split(' ').first;
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Expanded(
      child: Column(
        children: <Widget>[
          Text(value, style: text.titleLarge),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
