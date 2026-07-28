import 'package:flutter/material.dart';

import '../../core/theme/eddy_colors.dart';
import '../../core/theme/eddy_text.dart';
import '../../core/theme/eddy_theme.dart';

class EddyPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final double height;
  final double fontSize;
  final double radius;

  const EddyPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 54,
    this.fontSize = 15,
    this.radius = EddyRadius.md,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: height,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: c.brand,
          foregroundColor: c.brandInk,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
          textStyle: EddyText.buttonPrimary(c, size: fontSize),
        ),
        child: Text(label),
      ),
    );
  }
}

class EddySecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final double height;
  final double fontSize;
  final double radius;

  const EddySecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 54,
    this.fontSize = 15,
    this.radius = EddyRadius.md,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: c.surfaceRaised,
          foregroundColor: c.ink,
          side: BorderSide(color: c.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
          textStyle: EddyText.buttonSecondary(c, size: fontSize),
        ),
        child: Text(label),
      ),
    );
  }
}

/// 44px round close/back control used on sheets and screen headers.
class EddyCircleButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;
  final String? semanticLabel;

  const EddyCircleButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.semanticLabel,
  });

  const EddyCircleButton.close({super.key, required this.onPressed})
      : child = const _CloseGlyph(),
        semanticLabel = 'Close';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: semanticLabel,
      button: true,
      child: SizedBox(
        width: kEddyMinHit,
        height: kEddyMinHit,
        child: Material(
          color: c.surfaceRaised,
          shape: CircleBorder(side: BorderSide(color: c.line)),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _CloseGlyph extends StatelessWidget {
  const _CloseGlyph();

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.close, size: 20, color: context.colors.ink2);
  }
}

class BackGlyph extends StatelessWidget {
  const BackGlyph({super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.arrow_back_ios_new, size: 16, color: context.colors.ink2);
  }
}
