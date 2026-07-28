import 'package:flutter/material.dart';

import '../../core/theme/eddy_colors.dart';
import '../../core/theme/eddy_text.dart';
import '../../core/theme/eddy_theme.dart';
import '../../data/models/launch_spot.dart';

/// Core component: section block — caps label, rows separated by 1px rules.
class SectionBlock extends StatelessWidget {
  final String label;
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  const SectionBlock({
    super.key,
    required this.label,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: EddySpace.x4),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(EddyRadius.lg),
        border: Border.all(color: c.line),
      ),
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(label.toUpperCase(), style: EddyText.label(c)),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// Key/value row inside a [SectionBlock], with the 1px top rule.
class SectionRow extends StatelessWidget {
  final String k;
  final String v;

  const SectionRow({super.key, required this.k, required this.v});

  SectionRow.from(KeyValueRow row, {super.key})
      : k = row.k,
        v = row.v;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: EddyText.secondary(c)),
          const SizedBox(width: EddySpace.x4),
          Expanded(
            child: Text(
              v,
              style: EddyText.rowValue(c),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
