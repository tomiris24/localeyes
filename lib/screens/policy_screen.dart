import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';

/// The privacy policy, read straight out of the asset it ships as.
///
/// One copy of the text, in `assets/legal/`, so the document the app shows
/// and the document in the repository can never drift apart.
class PolicyScreen extends StatelessWidget {
  const PolicyScreen({super.key});

  static const String asset = 'assets/legal/privacy-policy.md';

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: const Text('Privacy policy'),
      ),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(asset),
        builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
          final String? markdown = snapshot.data;
          if (markdown == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  for (final String block in markdown.split('\n\n'))
                    _block(block.trim(), text),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Headings, bullets and paragraphs — the only three things the document
  /// uses, so a full Markdown renderer would be a dependency for nothing.
  Widget _block(String block, TextTheme text) {
    if (block.isEmpty) return const SizedBox.shrink();

    if (block.startsWith('# ')) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Text(block.substring(2), style: text.headlineSmall),
      );
    }
    if (block.startsWith('## ')) {
      return Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.lg,
          bottom: AppSpacing.sm,
        ),
        child: Text(block.substring(3), style: text.titleMedium),
      );
    }
    if (block.startsWith('- ')) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final String line in block.split('\n- '))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                '•  ${_plain(line.replaceFirst('- ', ''))}',
                style: text.bodyLarge,
              ),
            ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(_plain(block), style: text.bodyLarge),
    );
  }

  /// The document is read, not parsed: the emphasis markers go, the words
  /// stay.
  String _plain(String line) =>
      line.replaceAll('\n', ' ').replaceAll('**', '').replaceAll('*', '');
}
