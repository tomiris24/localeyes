import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/mock_backend.dart';
import '../data/localeyes_api.dart';
import '../models/message.dart';
import '../providers/auth_controller.dart';
import '../widgets/avatar_circle.dart';
import 'app_feedback_screen.dart';

/// One conversation: the traveller and the person running the tour, or the
/// local they asked to meet.
///
/// New messages arrive by asking again every few seconds. That is unashamedly
/// simple — a socket would be the right answer for a busy chat, and it is the
/// first thing to change when there is traffic to justify it.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.peerId, required this.peerName});

  final String peerId;
  final String peerName;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const Duration _refreshEvery = Duration(seconds: 5);

  final LocalEyesApi _api = LocalEyesApi();
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  List<Message>? _messages;
  String? _error;
  bool _sending = false;
  Timer? _timer;

  String get _me => AuthController.instance.account?.id ?? '';

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(_refreshEvery, (_) => _load(quietly: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool quietly = false}) async {
    try {
      final List<Message> messages = await _api.fetchMessages(widget.peerId);
      if (!mounted) return;
      final bool grew = messages.length != (_messages?.length ?? -1);
      setState(() {
        _messages = messages;
        _error = null;
      });
      if (grew) _scrollToEnd();
    } on ApiException catch (error) {
      if (!mounted || quietly) return;
      setState(() => _error = error.message);
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _send() async {
    final String text = _input.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    try {
      final Message sent = await _api.sendMessage(widget.peerId, text);
      if (!mounted) return;
      setState(() {
        _messages = <Message>[...?_messages, sent];
        _sending = false;
        _input.clear();
      });
      _scrollToEnd();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Message>? messages = _messages;

    return Scaffold(
      appBar: AppBar(titleSpacing: AppSpacing.lg, title: Text(widget.peerName)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: <Widget>[
              Expanded(
                child: switch ((messages, _error)) {
                  (_, final String message?) => _Centred(text: message),
                  (null, _) => const Center(child: CircularProgressIndicator()),
                  (final List<Message> list, _) when list.isEmpty => _Centred(
                    text:
                        'Say hello. ${widget.peerName.split(' ').first} sees '
                        'this in their own messages.',
                  ),
                  (final List<Message> list, _) => ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    itemCount: list.length,
                    itemBuilder: (BuildContext context, int index) => _Bubble(
                      message: list[index],
                      mine: list[index].isMine(_me),
                    ),
                  ),
                },
              ),
              _composer(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _composer(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: context.palette.surface,
        border: Border(top: BorderSide(color: context.palette.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: _input,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Your message…',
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
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(
              width: 48,
              height: 48,
              child: Material(
                color: context.palette.brandDeep,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _sending ? null : _send,
                  child: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine});

  final Message message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        decoration: BoxDecoration(
          color: mine ? context.palette.brandDeep : context.palette.surface,
          borderRadius: AppRadius.cardAll,
          border: mine ? null : Border.all(color: context.palette.line),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            fontSize: 15,
            height: 1.4,
            color: mine ? Colors.white : context.palette.ink,
          ),
        ),
      ),
    );
  }
}

class _Centred extends StatelessWidget {
  const _Centred({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    ),
  );
}

/// Every conversation this account is in.
class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final LocalEyesApi _api = LocalEyesApi();

  List<ChatThread>? _threads;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final List<ChatThread> threads = await _api.fetchChats();
      if (!mounted) return;
      setState(() {
        _threads = threads;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: const Text('Messages'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: <Widget>[
              const _FeedbackTile(),
              const Divider(height: 1),
              Expanded(child: _list(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context) {
    final List<ChatThread>? threads = _threads;
    final TextTheme text = Theme.of(context).textTheme;

    return switch ((threads, _error)) {
            (_, final String message?) => _Centred(text: message),
            (null, _) => const Center(child: CircularProgressIndicator()),
            (final List<ChatThread> list, _) when list.isEmpty =>
              const _Centred(
                text:
                    'No conversations yet. Message a guide from their tour, or '
                    'a local from their profile.',
              ),
            (final List<ChatThread> list, _) => RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                itemCount: list.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (BuildContext context, int index) {
                  final ChatThread thread = list[index];
                  return ListTile(
                    leading: AvatarCircle(initials: _initials(thread.peerName)),
                    title: Text(thread.peerName, style: text.titleSmall),
                    subtitle: Text(
                      thread.lastText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    trailing: thread.unread == 0
                        ? null
                        : CircleAvatar(
                            radius: 11,
                            backgroundColor: context.palette.brandDeep,
                            child: Text(
                              '${thread.unread}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) => ChatScreen(
                            peerId: thread.peerId,
                            peerName: thread.peerName,
                          ),
                        ),
                      );
                      await _load();
                    },
                  );
                },
              ),
            ),
          };
  }

  static String _initials(String name) {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length < 2) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

/// The way into app feedback, kept here because "a message to the team" is
/// what it is — and Messages is where somebody looks for it.
class _FeedbackTile extends StatelessWidget {
  const _FeedbackTile();

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: context.palette.brandDeep,
        child: const Icon(Icons.favorite_rounded, size: 18, color: Colors.white),
      ),
      title: Text('LocalEyes team', style: text.titleSmall),
      subtitle: Text(
        'Tell us what you think of the app',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: text.bodySmall,
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const AppFeedbackScreen(),
        ),
      ),
    );
  }
}
