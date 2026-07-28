import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/eddy_colors.dart';
import '../../../core/theme/eddy_text.dart';
import '../../../core/theme/eddy_theme.dart';
import '../../../data/models/launch_spot.dart';
import '../../../data/models/spot_enums.dart';
import '../../../data/models/spot_report.dart';
import '../../widgets/dashed_border.dart';
import '../../widgets/eddy_buttons.dart';

/// Post a report — fast, used standing on a riverbank. Type grid, short
/// note, optional photo, one big post button.
class ReportComposerScreen extends StatefulWidget {
  final LaunchSpot spot;

  /// Pre-filled note when arriving from a trip summary.
  final String? initialNote;

  const ReportComposerScreen({super.key, required this.spot, this.initialNote});

  @override
  State<ReportComposerScreen> createState() => _ReportComposerScreenState();
}

class _ReportComposerScreenState extends State<ReportComposerScreen> {
  ReportType _type = ReportType.conditions;
  late final TextEditingController _note =
      TextEditingController(text: widget.initialNote);
  XFile? _photo;
  bool _posting = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  EddyCircleButton.close(onPressed: Get.back),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Post a report', style: EddyText.sheetTitle(c)),
                      Text(widget.spot.name, style: EddyText.small(c)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.0,
                    children: [
                      for (final t in ReportType.values) _typeCard(c, t),
                    ],
                  ),
                  const SizedBox(height: EddySpace.x4),
                  TextField(
                    controller: _note,
                    maxLines: 4,
                    minLines: 4,
                    style: EddyText.body(c).copyWith(height: 1.5),
                    decoration: InputDecoration(
                      hintText: 'What should paddlers know? Keep it short.',
                      hintStyle: EddyText.body(c).copyWith(color: c.ink3),
                      filled: true,
                      fillColor: c.surfaceRaised,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(EddyRadius.md),
                        borderSide: BorderSide(color: c.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(EddyRadius.md),
                        borderSide: BorderSide(color: c.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(EddyRadius.md),
                        borderSide: BorderSide(color: c.brand, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: EddySpace.x4),
                  _photoButton(c),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EddyPrimaryButton(
                    label: _posting ? 'Posting…' : 'Post report',
                    height: 58,
                    fontSize: 17,
                    radius: EddyRadius.lg,
                    onPressed: _posting ? () {} : _post,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Posted as Sam · visible to paddlers straight away',
                    style: EddyText.caption(c),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeCard(EddyColors c, ReportType t) {
    final selected = _type == t;
    return InkWell(
      onTap: () => setState(() => _type = t),
      borderRadius: BorderRadius.circular(EddyRadius.md),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? c.surfaceRaised : Colors.transparent,
          borderRadius: BorderRadius.circular(EddyRadius.md),
          border: Border.all(
            color: selected ? c.brand : c.line,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(t.label,
                style: EddyText.heading(c).copyWith(
                    fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(t.sub, style: EddyText.small(c), maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _photoButton(EddyColors c) {
    return InkWell(
      onTap: _pickPhoto,
      borderRadius: BorderRadius.circular(EddyRadius.md),
      child: DashedBorderBox(
        color: c.line,
        radius: EddyRadius.md,
        child: SizedBox(
        height: 64,
        child: _photo != null
            ? Row(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(12)),
                    child: Image.file(
                      File(_photo!.path),
                      width: 88,
                      height: 64,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Photo attached — tap to change',
                        style: EddyText.buttonSecondary(c)),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: c.ink2, width: 1.5),
                    ),
                    child: Text('+',
                        style: TextStyle(
                          fontFamily: EddyText.ui,
                          fontSize: 15,
                          height: 1.0,
                          fontWeight: FontWeight.w500,
                          color: c.ink2,
                        )),
                  ),
                  const SizedBox(width: 10),
                  Text('Add a photo — optional',
                      style: EddyText.buttonSecondary(c)
                          .copyWith(fontWeight: FontWeight.w500, color: c.ink2)),
                ],
              ),
        ),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 2048,
      );
      if (picked != null) setState(() => _photo = picked);
    } catch (_) {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2048,
      );
      if (picked != null) setState(() => _photo = picked);
    }
  }

  Future<void> _post() async {
    final note = _note.text.trim();
    if (note.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a short note before posting.')),
      );
      return;
    }
    setState(() => _posting = true);
    final report = SpotReport(
      spotId: widget.spot.id,
      type: _type,
      note: note,
      photoPath: _photo?.path,
      author: 'Sam K.',
      postedAt: DateTime.now(),
    );
    await Hive.box<SpotReport>('reportBox').add(report);
    Get.back();
    ScaffoldMessenger.of(Get.context!).showSnackBar(
      const SnackBar(content: Text('Report posted — thanks for the heads-up.')),
    );
  }
}
