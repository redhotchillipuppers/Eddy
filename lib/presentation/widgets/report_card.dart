import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme/eddy_colors.dart';
import '../../core/theme/eddy_text.dart';
import '../../core/theme/eddy_theme.dart';
import '../../data/models/spot_enums.dart';
import '../../data/models/spot_report.dart';
import 'photo_placeholder.dart';

/// Core component: report card — type tag + freshness, note, optional photo,
/// author. No reputation, no upvotes, by design.
class ReportCard extends StatelessWidget {
  final SpotReport report;

  const ReportCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(EddyRadius.md),
        border: Border.all(color: c.line),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  border: Border.all(color: c.line),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  report.type.label.toUpperCase(),
                  style: TextStyle(
                    fontFamily: EddyText.ui,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.06 * 11,
                    color: c.ink2,
                  ),
                ),
              ),
              const Spacer(),
              Text(report.whenLabel, style: EddyText.data(c)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            report.note,
            style: EddyText.body(c).copyWith(fontSize: 14, height: 1.5),
          ),
          if (report.photoPath != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                File(report.photoPath!),
                height: 72,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    PhotoPlaceholder(label: report.photoLabel ?? 'photo', height: 72),
              ),
            ),
          ] else if (report.photoLabel != null) ...[
            const SizedBox(height: 10),
            PhotoPlaceholder(label: report.photoLabel!, height: 72),
          ],
          const SizedBox(height: 8),
          Text(report.author, style: EddyText.caption(c)),
        ],
      ),
    );
  }
}
