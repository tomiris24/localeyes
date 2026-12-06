import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/local_store.dart';

/// Three cards on the first launch, and never again.
///
/// A tester who opened the link cold said the app's best parts were easy to
/// miss: the facts on a tour, the meetups, and everything behind the "+"
/// button. This says those three things once, in the order somebody meets
/// them, and gets out of the way.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pages = PageController();
  int _page = 0;

  static const List<_IntroPage> _content = <_IntroPage>[
    _IntroPage(
      icon: Icons.fact_check_outlined,
      title: 'Compare guides on what decides the day',
      body:
          'Every tour states how hard it is, how long you are on your feet, '
          'how big the group really is and how good the guide’s English '
          'is. No profile here can stay silent about them.',
    ),
    _IntroPage(
      icon: Icons.waving_hand_rounded,
      title: 'Or just meet somebody who lives here',
      body:
          'Locals say when they are free and what they are into. The meeting '
          'place is public by default, and they confirm before you go.',
    ),
    _IntroPage(
      icon: Icons.add_circle_outline_rounded,
      title: 'The + button holds the rest',
      body:
          'Places locals love, guide picks, trip notes, the catalog — and '
          'publishing your own tour or local profile. It is the violet circle '
          'in the middle of the bar.',
    ),
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await LocalStore.setIntroSeen();
    widget.onDone();
  }

  void _next() {
    if (_page == _content.length - 1) {
      _finish();
      return;
    }
    _pages.nextPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool last = _page == _content.length - 1;

    return Scaffold(
      backgroundColor: context.palette.tintedCanvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: <Widget>[
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: TextButton(
                      onPressed: _finish,
                      child: const Text('Skip'),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _content.length,
                    onPageChanged: (int page) => setState(() => _page = page),
                    itemBuilder: (BuildContext context, int index) =>
                        _content[index],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (int i = 0; i < _content.length; i++)
                      Container(
                        width: i == _page ? 18 : 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i == _page
                              ? context.palette.brand
                              : context.palette.line,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _next,
                      child: Text(last ? 'Start exploring' : 'Next'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IntroPage extends StatelessWidget {
  const _IntroPage({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.palette.surfaceHigh,
              borderRadius: AppRadius.cardAll,
            ),
            child: Icon(icon, size: 28, color: context.palette.brandDeep),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: text.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(body, style: text.bodyMedium),
        ],
      ),
    );
  }
}
