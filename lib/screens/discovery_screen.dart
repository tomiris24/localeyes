import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/local_person.dart';
import '../models/tour.dart';
import '../providers/app_state.dart';
import '../providers/auth_controller.dart';
import '../providers/data_store.dart';
import '../providers/settings_controller.dart';
import '../widgets/avatar_circle.dart';
import '../widgets/brand_mark.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/match_sheet.dart';
import '../widgets/section_header.dart';
import '../widgets/tour_card.dart';
import 'cart_screen.dart';
import 'home_shell.dart';
import 'local_profile_screen.dart';
import 'spots_screen.dart';
import 'store_screen.dart';
import 'tour_detail_screen.dart';
import 'trip_notes_screen.dart';

/// The home screen: who you are, what you are looking for, and the three
/// ways in — people to meet, a category to browse, a tour to book.
///
/// The greeting and the search sit on the page itself rather than in an app
/// bar: this is the screen somebody opens first, and it should read as a
/// place rather than a toolbar with a list under it.
class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scroll = ScrollController();

  String _category = 'All';
  String _query = '';
  MatchFilters _match = const MatchFilters();

  /// The pause after the last keystroke before the feed is filtered.
  static const Duration _searchDebounce = Duration(milliseconds: 300);
  Timer? _debounce;

  /// A photograph and an icon for each category the taxonomy ships with.
  static const Map<String, (String, IconData)> _categoryArt =
      <String, (String, IconData)>{
        'Mountains': ('assets/images/kolsai.jpg', Icons.landscape_rounded),
        'Food': ('assets/images/medeu.jpg', Icons.restaurant_rounded),
        'Photography': ('assets/images/koktobe.jpg', Icons.camera_alt_rounded),
        'City walk': (
          'assets/images/zenkov.jpg',
          Icons.directions_walk_rounded,
        ),
        'Culture': ('assets/images/zenkov.jpg', Icons.museum_rounded),
        'Ski': ('assets/images/shymbulak.jpg', Icons.downhill_skiing_rounded),
      };

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The search view drops the blocks above the results, so the list is
  /// brought back to the top rather than left wherever it was scrolled to.
  void _backToTop() {
    if (!_scroll.hasClients || _scroll.offset == 0) return;
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  List<Tour> get _results {
    return DataStore.instance.tours.where((Tour tour) {
      final bool byCategory = _category == 'All' || tour.category == _category;
      final bool byQuery =
          _query.isEmpty ||
          tour.title.toLowerCase().contains(_query) ||
          tour.area.toLowerCase().contains(_query) ||
          tour.guide.name.toLowerCase().contains(_query);
      final bool byMatchCategory =
          _match.category == null || tour.category == _match.category;
      final bool byPace =
          _match.pace == null || tour.facts.difficulty == _match.pace;
      final bool byLanguage =
          _match.language == null ||
          tour.guide.languages.contains(_match.language);
      return byCategory && byQuery && byMatchCategory && byPace && byLanguage;
    }).toList();
  }

  /// The people shown on the home screen — the soonest available first.
  List<LocalPerson> get _people {
    final List<LocalPerson> people = List<LocalPerson>.of(
      DataStore.instance.people,
    );
    people.sort(
      (LocalPerson a, LocalPerson b) =>
          a.availability.index.compareTo(b.availability.index),
    );
    return people;
  }

  /// Tapping the selected category again clears it — the card is a filter,
  /// not a one-way door.
  void _selectCategory(String category) {
    setState(() {
      _category = _category == category ? 'All' : category;
      _match = const MatchFilters();
    });
    _backToTop();
  }

  /// Typing does not filter on every letter: the feed waits for a pause, so
  /// "mountain" rebuilds the list once instead of eight times.
  void _search(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDebounce, () {
      if (!mounted) return;
      setState(() => _query = value.trim().toLowerCase());
      _backToTop();
    });
  }

  Future<void> _openMatchSheet() async {
    final MatchFilters? filters = await showMatchSheet(context);
    if (filters == null || !mounted) return;
    setState(() {
      _match = filters;
      _category = 'All';
    });
  }

  void _clearFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _query = '';
      _category = 'All';
      _match = const MatchFilters();
    });
  }

  void _openTour(Tour tour) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => TourDetailScreen(tour: tour),
    ),
  );

  void _openPerson(LocalPerson person) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => LocalProfileScreen(person: person),
    ),
  );

  /// The greeting is the one thing on this screen that knows what time it is.
  String get _partOfDay {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String get _firstName {
    // The account's name, always, when there is one: the phone's own display
    // name is what a visitor with no account is greeted by.
    final String name =
        AuthController.instance.account?.name ??
        (SettingsController.instance.hasDisplayName
            ? SettingsController.instance.displayName
            : 'traveller');
    return name.trim().split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final AppState app = context.watch<AppState>();
    final List<Tour> results = _results;
    final bool filtered =
        _query.isNotEmpty || _category != 'All' || !_match.isEmpty;

    return Scaffold(
      backgroundColor: context.palette.tintedCanvas,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            // Browsing shows the whole home page; searching collapses it, so
            // what was typed and what was found stay on the same screen.
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              // Every block is keyed: the list gets shorter when a search
              // starts, and without a key Flutter would match the children by
              // position and rebuild the search field — losing the keyboard
              // in the middle of typing.
              children: <Widget>[
                KeyedSubtree(key: const ValueKey<String>('top'), child: _topBar(context)),
                if (!filtered)
                  KeyedSubtree(
                    key: const ValueKey<String>('greeting'),
                    child: _greeting(context),
                  ),
                KeyedSubtree(
                  key: const ValueKey<String>('search'),
                  child: _searchRow(context),
                ),
                const SizedBox(key: ValueKey<String>('gap'), height: AppSpacing.lg),
                if (filtered) ...<Widget>[
                  KeyedSubtree(
                    key: const ValueKey<String>('chips'),
                    child: _categoryChips(context),
                  ),
                  const SizedBox(
                    key: ValueKey<String>('chips-gap'),
                    height: AppSpacing.lg,
                  ),
                ] else ...<Widget>[
                  KeyedSubtree(
                    key: const ValueKey<String>('home'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _buddiesBanner(context),
                        const SizedBox(height: AppSpacing.xl),
                        _popularNearby(context),
                        const SizedBox(height: AppSpacing.xl),
                        _moreInApp(context),
                        const SizedBox(height: AppSpacing.xl),
                        _forYou(context, app),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ),
                  ),
                ],
                KeyedSubtree(
                  key: const ValueKey<String>('tours'),
                  child: _tours(context, app, results, filtered),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Row(
        children: <Widget>[
          const BrandMark(size: 21),
          const Spacer(),
          CartBadgeButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const CartScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _greeting(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Text(
        '$_partOfDay,\n$_firstName 👋',
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 27,
          height: 1.2,
          fontWeight: FontWeight.w800,
          color: context.palette.ink,
        ),
      ),
    );
  }

  Widget _searchRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _search,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 14.5,
                color: context.palette.ink,
              ),
              decoration: InputDecoration(
                hintText: 'Search, mountains, a name…',
                hintStyle: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 14.5,
                  color: context.palette.inkMuted,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: context.palette.inkMuted,
                  size: 21,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 19),
                        onPressed: _clearFilters,
                      ),
                filled: true,
                fillColor: context.palette.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: const OutlineInputBorder(
                  borderRadius: AppRadius.pillAll,
                  borderSide: BorderSide.none,
                ),
                enabledBorder: const OutlineInputBorder(
                  borderRadius: AppRadius.pillAll,
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadius.pillAll,
                  borderSide: BorderSide(color: context.palette.brand),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // The three matching questions — the fastest way to a shortlist.
          GestureDetector(
            onTap: _openMatchSheet,
            child: Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.palette.surface,
                borderRadius: AppRadius.cardAll,
              ),
              child: Icon(
                Icons.tune_rounded,
                color: context.palette.brandDeep,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The one card that sends somebody to the other side of the app: the
  /// people, rather than the tours.
  Widget _buddiesBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Material(
        borderRadius: AppRadius.cardAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => HomeTabs.maybeOf(context)?.openLocals(),
          child: SizedBox(
            height: 150,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Image.asset('assets/images/medeu.jpg', fit: BoxFit.cover),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: 0.64,
                    child: ColoredBox(color: context.palette.brandDeep),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Find travel buddies\nin Almaty',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 17,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: context.palette.surface,
                              borderRadius: AppRadius.pillAll,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  'Explore',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: context.palette.ink,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 15,
                                  color: context.palette.brandDeep,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: _AvatarCluster(
                                people: _people.take(3).toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Categories, with the number of tours actually in each one — a count
  /// nobody made up.
  Widget _popularNearby(BuildContext context) {
    final List<String> categories = DataStore.instance.categories
        .where((String category) => category != 'All')
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            'Popular nearby',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.palette.ink,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              final String category = categories[index];
              final int count = DataStore.instance.tours
                  .where((Tour tour) => tour.category == category)
                  .length;
              final (String photo, IconData icon) =
                  _categoryArt[category] ??
                  ('assets/images/bigalmaty.jpg', Icons.place_rounded);

              return _CategoryCard(
                label: category,
                count: count,
                photo: photo,
                icon: icon,
                selected: _category == category,
                onTap: () => _selectCategory(category),
              );
            },
          ),
        ),
      ],
    );
  }

  /// The categories as pills — what replaces the big cards while a search or
  /// a filter is on, so switching category does not mean clearing first.
  Widget _categoryChips(BuildContext context) {
    final List<String> categories = <String>[
      'All',
      ...DataStore.instance.categories.where((String c) => c != 'All'),
    ];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          final String category = categories[index];
          return _FilterChip(
            label: category,
            selected: _category == category,
            onTap: () => _selectCategory(category),
          );
        },
      ),
    );
  }

  Widget _forYou(BuildContext context, AppState app) {
    final List<LocalPerson> people = _people.take(2).toList();
    if (people.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(
            title: 'For you',
            actionLabel: 'See all',
            onAction: () => HomeTabs.maybeOf(context)?.openLocals(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final LocalPerson person in people)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: _BuddyCard(
              person: person,
              saved: app.isLocalSaved(person.id),
              onToggleSaved: () => app.toggleSavedLocal(person.id),
              onTap: () => _openPerson(person),
            ),
          ),
      ],
    );
  }

  /// Three parts of the app that used to live only behind the "+" button in
  /// the bottom bar. A tester opening the link cold never found them, so they
  /// have a row on the page people actually read.
  Widget _moreInApp(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(
            title: 'More in LocalEyes',
            subtitle: 'Also under the + button in the bar below',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 108,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: <Widget>[
              _MoreCard(
                icon: Icons.place_outlined,
                title: 'Places locals love',
                subtitle: 'Spots people added themselves',
                onTap: () => _open(context, const SpotsScreen()),
              ),
              const SizedBox(width: AppSpacing.md),
              _MoreCard(
                icon: Icons.storefront_rounded,
                title: 'Guide picks',
                subtitle: 'Kit the guides suggest',
                onTap: () => _open(context, const StoreScreen()),
              ),
              const SizedBox(width: AppSpacing.md),
              _MoreCard(
                icon: Icons.checklist_rounded,
                title: 'Trip notes',
                subtitle: 'Your list, kept on this phone',
                onTap: () => _open(context, const TripNotesScreen()),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _open(BuildContext context, Widget screen) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (BuildContext context) => screen),
  );

  Widget _tours(
    BuildContext context,
    AppState app,
    List<Tour> results,
    bool filtered,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(
            title: filtered ? 'Your matches' : 'Tours near Almaty',
            subtitle:
                '${results.length} ${results.length == 1 ? "tour" : "tours"} '
                'from local guides',
            actionLabel: filtered ? 'Reset' : null,
            onAction: filtered ? _clearFilters : null,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SizedBox(
              height: 260,
              child: EmptyState(
                icon: Icons.travel_explore_rounded,
                title: 'No tours match that',
                message:
                    'Try another category, or clear the filters and browse '
                    'everything we have in Almaty.',
                actionLabel: 'Clear filters',
                onAction: _clearFilters,
              ),
            ),
          )
        else
          for (final Tour tour in results)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: TourCard(
                tour: tour,
                isSaved: app.isSaved(tour.id),
                onToggleSaved: () => app.toggleSaved(tour.id),
                onTap: () => _openTour(tour),
              ),
            ),
      ],
    );
  }
}

/// The overlapping faces on the buddies banner.
class _AvatarCluster extends StatelessWidget {
  const _AvatarCluster({required this.people});

  final List<LocalPerson> people;

  @override
  Widget build(BuildContext context) {
    final int more = DataStore.instance.people.length - people.length;

    // On a narrow phone the faces scale down rather than push the button off
    // the card.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 34.0 + (people.length - 1) * 21,
            height: 34,
            child: Stack(
              children: <Widget>[
                for (int index = 0; index < people.length; index++)
                  Positioned(
                    left: index * 21,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: AvatarCircle(
                        initials: people[index].initials,
                        size: 30,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (more > 0) ...<Widget>[
            const SizedBox(width: 6),
            Text(
              '+$more',
              maxLines: 1,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One category: a photograph, an icon, and how many tours are in it.
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.label,
    required this.count,
    required this.photo,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final String photo;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 136,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: AppRadius.cardAll,
          border: Border.all(
            color: selected ? context.palette.brandDeep : Colors.transparent,
            width: 2,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(photo, fit: BoxFit.cover),
            ColoredBox(color: context.palette.photoScrim),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 17, color: Colors.white),
                  ),
                  const Spacer(),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '$count ${count == 1 ? "tour" : "tours"}',
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A person on the home screen: who they are, when they are free, and what
/// they are into.
/// One of the "More in LocalEyes" cards: an icon, a name and one line about
/// what is behind it.
class _MoreCard extends StatelessWidget {
  const _MoreCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return SizedBox(
      width: 184,
      child: Material(
        color: context.palette.surface,
        borderRadius: AppRadius.cardAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardAll,
              border: Border.all(color: context.palette.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: 22, color: context.palette.brandDeep),
                const Spacer(),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BuddyCard extends StatelessWidget {
  const _BuddyCard({
    required this.person,
    required this.saved,
    required this.onToggleSaved,
    required this.onTap,
  });

  final LocalPerson person;
  final bool saved;
  final VoidCallback onToggleSaved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool freeNow =
        person.availability == Availability.today ||
        person.availability == Availability.tomorrow;

    return Material(
      color: context.palette.surface,
      borderRadius: AppRadius.cardAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AvatarCircle(initials: person.initials, size: 56),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${person.name}, ${person.age}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: context.palette.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.place_outlined,
                              size: 13,
                              color: context.palette.inkMuted,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                person.neighbourhood,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12.5,
                                  color: context.palette.inkMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (freeNow) ...<Widget>[
                          const SizedBox(height: 6),
                          _FreePill(
                            label: person.availability == Availability.today
                                ? 'Free today'
                                : 'Free tomorrow',
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onToggleSaved,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      saved
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20,
                      color: saved
                          ? context.palette.brandDeep
                          : context.palette.inkMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                person.oneLiner,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13.5,
                  height: 1.4,
                  color: context.palette.ink,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final String interest in person.interests.take(3))
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: context.palette.chipTint,
                        borderRadius: AppRadius.pillAll,
                      ),
                      child: Text(
                        '· $interest',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.palette.brandDeep,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Free today" — the first thing a traveller looks for on this screen.
class _FreePill extends StatelessWidget {
  const _FreePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: context.palette.success.withValues(alpha: 0.12),
        borderRadius: AppRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: context.palette.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: context.palette.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One category pill in the search view.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Material(
      color: selected ? palette.brandDeep : palette.surface,
      shape: StadiumBorder(
        side: selected ? BorderSide.none : BorderSide(color: palette.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : palette.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
