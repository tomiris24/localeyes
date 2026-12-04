import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../data/api_client.dart';
import '../data/localeyes_api.dart';
import '../models/booking.dart';
import '../models/account.dart';
import '../models/guide.dart';
import '../models/tour.dart';
import '../state/app_state.dart';
import '../state/auth_controller.dart';
import '../state/data_store.dart';
import '../state/notes_controller.dart';
import '../state/settings_controller.dart';
import '../widgets/avatar_circle.dart';
import '../widgets/photo_header.dart';
import '../widgets/section_header.dart';
import '../widgets/tag_chip.dart';
import 'become_local_screen.dart';
import 'bookings_screen.dart';
import 'chat_screen.dart';
import 'guide_profile_screen.dart';
import 'meetups_screen.dart';
import 'policy_screen.dart';
import 'my_tours_screen.dart';
import 'plans_screen.dart';
import 'saved_screen.dart';
import 'trip_notes_screen.dart';

/// Traveller profile. Verification and preferences are what make the
/// two-sided trust system work for guides as well.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// The tours this account published.
  static List<Tour> _myTours(Account? account) {
    if (account == null) return const <Tour>[];
    return DataStore.instance.toursOwnedBy(account.id);
  }

  /// The guide record behind this account, or an empty one built from the
  /// account itself, so a guide who has published nothing yet still sees
  /// their own page.
  static Guide _guideFor(Account account) {
    final List<Tour> tours = _myTours(account);
    if (tours.isNotEmpty) return tours.first.guide;

    return Guide(
      id: account.id,
      name: account.name,
      yearsOfExperience: 0,
      languages: const <String>[],
      rating: 0,
      tourCount: 0,
      responseTime: '',
      bio: '',
      isVerified: false,
    );
  }

  /// Two letters for the avatar, from whatever the traveller called
  /// themselves on this phone.
  static String _initials(String name) {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length < 2) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  /// Deleting an account cannot be undone, so it is spelled out before it
  /// happens rather than hidden behind a toast afterwards.
  static Future<void> _confirmDelete(
    BuildContext context,
    AuthController auth,
  ) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete your account?'),
        content: const Text(
          'Your profile, bookmarks, bookings, messages and anything you '
          'published are removed from the server immediately. This cannot be '
          'undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep my account'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await auth.deleteAccount();
      messenger.showSnackBar(
        const SnackBar(content: Text('Your account and its data are gone.')),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  /// Picks what the traveller is into, from the one list a local's interests
  /// are also chosen from — otherwise the two could never be matched.
  static Future<void> _editInterests(BuildContext context, AppState app) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (BuildContext context, ScrollController controller) =>
            ListenableBuilder(
              listenable: app,
              builder: (BuildContext context, Widget? child) => ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                children: <Widget>[
                  const SectionHeader(
                    title: 'What are you into?',
                    subtitle: 'Locals are matched against this',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final String interest
                          in DataStore.instance.interests)
                        FilterChip(
                          label: Text(interest),
                          showCheckmark: false,
                          selected: app.myInterests.contains(interest),
                          onSelected: (_) => app.toggleInterest(interest),
                          backgroundColor: context.palette.surfaceHigh,
                          selectedColor: context.palette.brandDeep,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: app.myInterests.contains(interest)
                                ? Colors.white
                                : context.palette.ink,
                          ),
                          side: BorderSide(color: context.palette.line),
                        ),
                    ],
                  ),
                ],
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState app = AppScope.of(context);
    final AuthController auth = context.watch<AuthController>();
    final SettingsController settings = context.watch<SettingsController>();
    final NotesController notes = context.watch<NotesController>();
    final Account? account = auth.account;
    final bool isGuide = account?.role == UserRole.guide;
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const PhotoHeader(title: 'Profile'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: <Widget>[
              Container(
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
                          initials: _initials(
                            account?.name ?? settings.displayName,
                          ),
                          size: 60,
                          isVerified: account?.isVerified ?? false,
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                account?.name ?? settings.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleLarge,
                              ),
                              if (account != null) ...<Widget>[
                                const SizedBox(height: 2),
                                Text(
                                  account.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall,
                                ),
                              ],
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: <Widget>[
                                  if (account != null)
                                    TagChip(
                                      label: account.role.label,
                                      icon: Icons.badge_outlined,
                                      dense: true,
                                    ),
                                  TagChip(
                                    label: (account?.isVerified ?? false)
                                        ? 'ID verified'
                                        : 'ID not verified',
                                    icon: (account?.isVerified ?? false)
                                        ? Icons.verified_user_outlined
                                        : Icons.gpp_maybe_outlined,
                                    tone: (account?.isVerified ?? false)
                                        ? ChipTone.success
                                        : ChipTone.outline,
                                    dense: true,
                                  ),
                                  // Only a guide pays for a tier, so a
                                  // traveller is not shown one at all.
                                  if (account != null &&
                                      account.role == UserRole.guide)
                                    TagChip(
                                      // An expired tier is named, not hidden:
                                      // it was paid for, it just ran out.
                                      label: account.plan.isPaid &&
                                              !account.isPlanActive
                                          ? '${account.plan.label} ended'
                                          : account.plan.label,
                                      icon: account.plan.isPaid
                                          ? Icons.workspace_premium_outlined
                                          : Icons.storefront_outlined,
                                      tone: account.isPlanActive
                                          ? ChipTone.success
                                          : ChipTone.outline,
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
                    _AccountStats(
                      isGuide: isGuide,
                      saved: app.savedTours.length,
                      meetups: app.meetups.length,
                      tours: _myTours(account).length,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(title: 'Your lists'),
              const SizedBox(height: AppSpacing.md),
              _MenuTile(
                icon: Icons.bookmark_outline_rounded,
                title: 'Saved tours',
                subtitle: app.savedTours.isEmpty
                    ? 'Nothing saved yet'
                    : '${app.savedTours.length} waiting for you',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => const SavedScreen(),
                  ),
                ),
              ),
              if (isGuide && account != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                _MenuTile(
                  icon: Icons.edit_calendar_rounded,
                  title: 'My tours',
                  subtitle: _myTours(account).isEmpty
                      ? 'Publish your first tour'
                      : 'Publish, edit or take one down',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => const MyToursScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MenuTile(
                  icon: Icons.workspace_premium_outlined,
                  title: 'Plans',
                  subtitle: account.planStatusLine,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => const PlansScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MenuTile(
                  icon: Icons.hiking_rounded,
                  title: 'My public profile',
                  subtitle: _myTours(account).isEmpty
                      ? 'How travellers see you'
                      : '${_myTours(account).length} tours published',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => GuideProfileScreen(
                        guide: _guideFor(account),
                        isMe: true,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              _MenuTile(
                icon: Icons.event_available_outlined,
                title: 'My bookings',
                subtitle: 'What you asked to join, and the answers',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => const BookingsScreen(),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _MenuTile(
                icon: Icons.forum_outlined,
                title: 'Messages',
                subtitle: 'Conversations with guides and locals',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => const ChatsScreen(),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _MenuTile(
                icon: Icons.handshake_outlined,
                title: 'My meetups',
                subtitle: app.meetups.isEmpty
                    ? 'Nobody asked to meet yet'
                    : '${app.meetups.length} sent',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => const MeetupsScreen(),
                  ),
                ),
              ),
              if (isGuide) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                _MenuTile(
                  icon: Icons.inbox_outlined,
                  title: 'Booking requests',
                  subtitle: 'Travellers asking to join your tours',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          const BookingsScreen(incoming: true),
                    ),
                  ),
                ),
              ],
              if (account?.isLocal ?? false) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                _MenuTile(
                  icon: Icons.mark_email_unread_outlined,
                  title: 'Requests to meet',
                  subtitle: 'Travellers who want to meet you',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          const MeetupsScreen(incoming: true),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              _MenuTile(
                icon: Icons.checklist_rounded,
                title: 'Trip notes',
                subtitle: notes.notes.isEmpty
                    ? 'Nothing written down yet'
                    : '${notes.remaining} left of ${notes.notes.length}',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => const TripNotesScreen(),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(
                title: 'On this phone',
                subtitle: 'Kept locally, with or without a connection',
              ),
              const SizedBox(height: AppSpacing.md),
              const _AppearanceCard(),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: isGuide ? 'What I show people' : 'What I like',
                subtitle: isGuide
                    ? 'Travellers see this before they book'
                    : 'Guides see this before they accept a booking',
                actionLabel: 'Edit',
                onAction: () => _editInterests(context, app),
              ),
              const SizedBox(height: AppSpacing.md),
              if (app.myInterests.isEmpty)
                Text(
                  'Nothing picked yet — Edit says what you are into, and the '
                  'locals you see are matched on it.',
                  style: text.bodyMedium,
                )
              else
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final String interest in app.myInterests)
                      TagChip(label: interest),
                  ],
                ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(title: 'Safety'),
              const SizedBox(height: AppSpacing.md),
              const _MenuTile(
                icon: Icons.badge_outlined,
                title: 'Identity document',
                subtitle: 'Checked on 2 Oct 2026',
              ),
              const _MenuTile(
                icon: Icons.share_location_rounded,
                title: 'Share live location',
                subtitle: 'Always ask before a tour starts',
              ),
              const _MenuTile(
                icon: Icons.support_agent_rounded,
                title: 'Safety manager',
                subtitle: 'Available 24/7 during a tour',
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(
                title: 'Privacy and data',
                subtitle: 'What we keep, and how to get rid of it',
              ),
              const SizedBox(height: AppSpacing.md),
              _MenuTile(
                icon: Icons.policy_outlined,
                title: 'Privacy policy',
                subtitle: 'What is stored, where, and who can see it',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => const PolicyScreen(),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _MenuTile(
                icon: Icons.delete_forever_outlined,
                title: 'Delete my account',
                subtitle: 'Removes everything, immediately and for good',
                onTap: () => _confirmDelete(context, auth),
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Account'),
              const SizedBox(height: AppSpacing.md),
              if (account != null) ...<Widget>[
                _NameCard(name: account.name),
                const SizedBox(height: AppSpacing.sm),
              ],
              const _MenuTile(
                icon: Icons.credit_card_rounded,
                title: 'Payment methods',
                subtitle: 'Deposit 20%, the rest after the tour',
              ),
              const _MenuTile(
                icon: Icons.translate_rounded,
                title: 'App language',
                subtitle: 'English',
              ),
              const SizedBox(height: AppSpacing.md),
              // Anyone can switch sides. A traveller who liked the city is the
              // most likely person to sign up as a local back home.
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) =>
                        const BecomeLocalScreen(),
                  ),
                ),
                icon: const Icon(Icons.waving_hand_rounded, size: 19),
                label: const Text('Become a local'),
              ),
              const SizedBox(height: AppSpacing.sm),
              // Signing out is the only account action that belongs here:
              // this person already has an account, so there is nothing to
              // create. The sign-in form comes back by itself, because
              // AuthGate is watching the same controller.
              OutlinedButton.icon(
                onPressed: auth.signOut,
                icon: const Icon(Icons.logout_rounded, size: 19),
                label: const Text('Log out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// Set on the tiles that lead somewhere. The rest are read-only rows.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    final Widget body = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.line),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.palette.brandTint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: context.palette.brand),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: context.palette.inkMuted),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: onTap == null
          ? body
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: body,
            ),
    );
  }
}

/// The dark-mode switch. The choice is written to the phone immediately, and
/// `main()` reads it back before the first frame on the next launch — which
/// is why a dark app opens dark, with no white flash in between.
class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard();

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = context.watch<SettingsController>();
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 4, AppSpacing.sm, 4),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: context.palette.line),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Dark mode', style: text.titleSmall),
                Text(
                  settings.darkMode == null
                      ? 'Following your phone'
                      : 'Saved on this phone',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          Switch(
            value: settings.isDark(context),
            onChanged: settings.setDarkMode,
            activeThumbColor: context.palette.brandDeep,
          ),
        ],
      ),
    );
  }
}

/// The name everything else uses: the one on the account.
///
/// It used to be a preference kept on the phone, which meant the profile
/// greeted you as one person while your tours and your messages carried
/// another. Changing it here changes it on the account, and the server
/// carries it to the tours and the local profile that were published under
/// the old one.
class _NameCard extends StatefulWidget {
  const _NameCard({required this.name});

  final String name;

  @override
  State<_NameCard> createState() => _NameCardState();
}

class _NameCardState extends State<_NameCard> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.name,
  );
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String name = _controller.text.trim();
    if (name == widget.name) return;

    setState(() => _saving = true);
    try {
      final Account saved = await LocalEyesApi().updateAccount(name: name);
      AuthController.instance.adopt(saved);
      if (!mounted) return;
      setState(() => _saving = false);
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text('Saved as ${saved.name}')));
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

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
          Text('Your name', style: text.titleSmall),
          const SizedBox(height: 2),
          Text(
            'Shown on your tours, your messages and your requests.',
            style: text.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                  decoration: InputDecoration(
                    hintText: 'Your full name',
                    filled: true,
                    fillColor: context.palette.surfaceHigh,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: 12,
                    ),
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
              ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, AppSize.buttonMedium),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The three numbers at the top of the profile.
///
/// Every one of them is counted from a record: bookings and requests come
/// from the server, saved tours from the account. Nothing here is a
/// placeholder — a number nobody earned is the kind of thing a traveller
/// decides to trust the app on.
class _AccountStats extends StatefulWidget {
  const _AccountStats({
    required this.isGuide,
    required this.saved,
    required this.meetups,
    required this.tours,
  });

  final bool isGuide;
  final int saved;
  final int meetups;
  final int tours;

  @override
  State<_AccountStats> createState() => _AccountStatsState();
}

class _AccountStatsState extends State<_AccountStats> {
  int? _bookings;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final List<Booking> bookings = widget.isGuide
          ? await LocalEyesApi().fetchIncomingBookings()
          : await LocalEyesApi().fetchMyBookings();
      if (!mounted) return;
      setState(() => _bookings = bookings.length);
    } on ApiException {
      // The profile is readable without the number; a dash says it is not in.
    }
  }

  @override
  Widget build(BuildContext context) {
    final String bookings = _bookings?.toString() ?? '—';

    return Row(
      children: <Widget>[
        if (widget.isGuide) ...<Widget>[
          _Stat(value: '${widget.tours}', label: 'Tours'),
          _Stat(value: bookings, label: 'Requests'),
        ] else ...<Widget>[
          _Stat(value: bookings, label: 'Bookings'),
          _Stat(value: '${widget.meetups}', label: 'Meetups'),
        ],
        _Stat(value: '${widget.saved}', label: 'Saved'),
      ],
    );
  }
}
