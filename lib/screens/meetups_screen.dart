import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/mock_backend.dart';
import '../data/localeyes_api.dart';
import '../models/local_person.dart';
import '../models/meetup.dart';
import '../providers/data_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/tag_chip.dart';
import 'chat_screen.dart';

/// "Let's meet" requests, from either side: what a traveller asked for, or
/// what came in for this account's local profile.
class MeetupsScreen extends StatefulWidget {
  const MeetupsScreen({super.key, this.incoming = false});

  /// True for the local's side, where the two answer buttons appear.
  final bool incoming;

  @override
  State<MeetupsScreen> createState() => _MeetupsScreenState();
}

class _MeetupsScreenState extends State<MeetupsScreen> {
  final LocalEyesApi _api = LocalEyesApi();

  List<Meetup>? _meetups;
  String? _error;
  String? _busyId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final List<Meetup> meetups = widget.incoming
          ? await _api.fetchIncomingMeetups()
          : await _api.fetchMyMeetups();
      if (!mounted) return;
      setState(() {
        _meetups = meetups;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    }
  }

  Future<void> _answer(Meetup meetup, MeetupStatus status) async {
    setState(() => _busyId = meetup.id);
    try {
      final Meetup saved = await _api.setMeetupStatus(meetup.id, status);
      if (!mounted) return;
      setState(() {
        _meetups = <Meetup>[
          for (final Meetup existing in _meetups ?? <Meetup>[])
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

  @override
  Widget build(BuildContext context) {
    final List<Meetup>? meetups = _meetups;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Text(widget.incoming ? 'Requests to meet' : 'My meetups'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: switch ((meetups, _error)) {
            (_, final String message?) => EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Could not load the list',
              message: message,
              actionLabel: 'Try again',
              onAction: _load,
            ),
            (null, _) => const Center(child: CircularProgressIndicator()),
            (final List<Meetup> list, _) when list.isEmpty => EmptyState(
              icon: Icons.handshake_outlined,
              title: widget.incoming
                  ? 'Nobody has asked yet'
                  : 'No meetups yet',
              message: widget.incoming
                  ? 'When a traveller asks to meet you, their message lands '
                        'here and you answer it.'
                  : 'Find somebody on the Locals tab and ask to meet — the '
                        'answer comes back here.',
            ),
            (final List<Meetup> list, _) => RefreshIndicator(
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
                itemBuilder: (BuildContext context, int index) => MeetupCard(
                  meetup: list[index],
                  incoming: widget.incoming,
                  busy: _busyId == list[index].id,
                  onAnswer: (MeetupStatus status) =>
                      _answer(list[index], status),
                ),
              ),
            ),
          },
        ),
      ),
    );
  }
}

/// One request, from whichever side is looking at it.
class MeetupCard extends StatelessWidget {
  const MeetupCard({
    super.key,
    required this.meetup,
    required this.incoming,
    required this.busy,
    required this.onAnswer,
  });

  final Meetup meetup;
  final bool incoming;
  final bool busy;
  final ValueChanged<MeetupStatus> onAnswer;

  /// Who it is about: the traveller for the local, the local for the
  /// traveller. A local who has since left the app is simply not named.
  String _who() {
    if (incoming) return meetup.travellerName;
    return _person()?.name ?? 'A local';
  }

  LocalPerson? _person() => DataStore.instance.people
      .where((LocalPerson p) => p.id == meetup.localId)
      .firstOrNull;

  /// The account on the other side of this request, or empty when there is
  /// nobody to write to — a request sent before accounts existed, or a local
  /// who has since left.
  String _peerId() =>
      incoming ? meetup.travellerId : (_person()?.ownerId ?? '');

  void _openChat(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) =>
          ChatScreen(peerId: _peerId(), peerName: _who()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool pending = meetup.status == MeetupStatus.pending;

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
              Expanded(child: Text(_who(), style: text.titleSmall)),
              const SizedBox(width: AppSpacing.sm),
              TagChip(
                label: meetup.status.label,
                dense: true,
                tone: switch (meetup.status) {
                  MeetupStatus.accepted => ChipTone.success,
                  MeetupStatus.declined => ChipTone.outline,
                  MeetupStatus.pending => ChipTone.soft,
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            <String>[
              if (meetup.when.isNotEmpty) meetup.when,
              if (meetup.meetingPlace.isNotEmpty) meetup.meetingPlace,
            ].join(' · '),
            style: text.bodySmall,
          ),
          if (meetup.message.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(meetup.message, style: text.bodyMedium),
          ],
          if (meetup.status == MeetupStatus.accepted &&
              _peerId().isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _openChat(context),
                icon: const Icon(Icons.forum_outlined, size: 18),
                label: Text('Message ${_who().split(' ').first}'),
              ),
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
                        : () => onAnswer(MeetupStatus.declined),
                    child: const Text('Not this time'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: busy
                        ? null
                        : () => onAnswer(MeetupStatus.accepted),
                    child: const Text('Let us meet'),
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
