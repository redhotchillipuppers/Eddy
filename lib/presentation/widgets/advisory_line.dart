import 'package:flutter/material.dart';

import '../../core/theme/eddy_colors.dart';
import '../../core/theme/eddy_text.dart';

const kAdvisoryText =
    'Watersports can be dangerous. Always wear a personal flotation device '
    'and assess the conditions against your own experience.';

/// The persistent advisory line on every conditions panel — always visible,
/// never blocking, readable but not alarming.
class AdvisoryLine extends StatelessWidget {
  final bool topRule;

  const AdvisoryLine({super.key, this.topRule = true});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        border: topRule ? Border(top: BorderSide(color: c.line)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 15,
            height: 15,
            margin: const EdgeInsets.only(top: 1),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.ink3, width: 1.5),
            ),
            child: Text(
              'i',
              style: TextStyle(
                fontFamily: EddyText.ui,
                fontSize: 10,
                height: 1.0,
                fontWeight: FontWeight.w600,
                color: c.ink3,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(kAdvisoryText, style: EddyText.advisory(c))),
        ],
      ),
    );
  }
}
