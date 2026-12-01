import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/api_client.dart';

/// The photograph of a tour, wherever it came from.
///
/// A tour that shipped with the app names a bundled asset; one a guide
/// published names a path on our server (`/uploads/...`). One widget decides
/// which, so no screen has to care, and a missing or unreachable picture
/// degrades to a flat panel instead of a red error box.
class TourPhoto extends StatelessWidget {
  const TourPhoto({super.key, required this.image, this.fit = BoxFit.cover});

  final String image;
  final BoxFit fit;

  /// Resolves what the server stored into something that can be fetched.
  static String urlFor(String image) =>
      image.startsWith('/') ? '${ApiClient.shared.host}$image' : image;

  bool get _isRemote =>
      image.startsWith('/') ||
      image.startsWith('http://') ||
      image.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    if (image.isEmpty) return _placeholder(context);

    if (_isRemote) {
      return Image.network(
        urlFor(image),
        fit: fit,
        errorBuilder: (BuildContext context, Object error, StackTrace? _) =>
            _placeholder(context),
      );
    }

    return Image.asset(
      image,
      fit: fit,
      errorBuilder: (BuildContext context, Object error, StackTrace? _) =>
          _placeholder(context),
    );
  }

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
