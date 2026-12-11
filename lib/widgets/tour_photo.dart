import 'dart:io';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// The photograph of a tour, wherever it came from.
///
/// A tour that shipped with the app names a bundled asset; one a guide
/// published names a file the phone picked, or a web address. One widget
/// decides which, so no screen has to care, and a missing picture degrades to
/// a flat panel instead of a red error box.
class TourPhoto extends StatelessWidget {
  const TourPhoto({super.key, required this.image, this.fit = BoxFit.cover});

  final String image;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (image.isEmpty) return _placeholder(context);

    if (image.startsWith('http')) {
      return Image.network(image, fit: fit, errorBuilder: _onError);
    }
    if (image.startsWith('/')) {
      return Image.file(File(image), fit: fit, errorBuilder: _onError);
    }
    return Image.asset(image, fit: fit, errorBuilder: _onError);
  }

  Widget _onError(BuildContext context, Object error, StackTrace? stack) =>
      _placeholder(context);

  Widget _placeholder(BuildContext context) => ColoredBox(
    color: context.palette.surfaceHigh,
    child: Center(
      child: Icon(
        Icons.photo_outlined,
        color: context.palette.inkMuted,
        size: 28,
      ),
    ),
  );
}
