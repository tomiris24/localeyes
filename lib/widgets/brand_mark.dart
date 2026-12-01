import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// The LocalEyes wordmark: the pin-and-eye mark, and the name.
///
/// The mark is the artwork the app icon is cut from, so the two read as one
/// brand. [color] tints only the name — the mark keeps its own colours, which
/// hold up on a page and over a photograph alike.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.color,
    this.size = 22,
    this.showName = true,
  });

  final Color? color;
  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final Color tint = color ?? context.palette.brandDeep;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Image.asset(
          'assets/images/brand_mark.png',
          height: size * 1.4,
          fit: BoxFit.contain,
        ),
        if (showName) ...<Widget>[
          SizedBox(width: size * 0.38),
          // On a narrow phone, or at a large text scale, the name shrinks
          // rather than running off the edge.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'LocalEyes',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: size * 0.95,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: tint,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The white sheet the sign-in form sits on, rounded where it meets the
/// photograph above it.
class SheetShape {
  SheetShape._();

  /// The radius of the sheet's top corners. The photograph bleeds this far
  /// behind the sheet so the corners show picture, not canvas.
  static const double cornerRadius = 32;

  static const BorderRadius border = BorderRadius.vertical(
    top: Radius.circular(cornerRadius),
  );
}
