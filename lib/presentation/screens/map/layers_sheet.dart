import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/map/basemap.dart';
import '../../../core/theme/eddy_colors.dart';
import '../../../core/theme/eddy_text.dart';
import '../../../core/theme/eddy_theme.dart';
import '../../../domain/controllers/settings_controller.dart';
import '../../widgets/eddy_buttons.dart';

/// Picks the basemap. Whatever is chosen here is also the default next launch —
/// there is one value, not a session override plus a preference that can drift
/// out of step with it.
Future<void> showLayersSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => const LayersSheet(),
  );
}

class LayersSheet extends StatelessWidget {
  const LayersSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final settings = Get.find<SettingsController>();
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(EddyRadius.sheet)),
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, 24 + bottomPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Text('Map layer', style: EddyText.sheetTitle(c)),
              const Spacer(),
              EddyCircleButton.close(
                  onPressed: () => Navigator.of(context).pop()),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Your choice is remembered for next time.',
            style: EddyText.caption(c),
          ),
          const SizedBox(height: 14),
          Obx(
            () => Column(
              children: [
                for (final basemap in BasemapMeta.all)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _LayerRow(
                      basemap: basemap,
                      selected: settings.basemap.value == basemap,
                      onTap: basemap.isAvailable
                          ? () {
                              settings.setBasemap(basemap);
                              Navigator.of(context).pop();
                            }
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LayerRow extends StatelessWidget {
  final Basemap basemap;
  final bool selected;
  final VoidCallback? onTap;

  const _LayerRow({
    required this.basemap,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final locked = onTap == null;

    return Opacity(
      opacity: locked ? 0.55 : 1,
      child: Material(
        color: selected ? c.surfaceRaised : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EddyRadius.md),
          side: BorderSide(color: selected ? c.brand : c.line, width: 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(EddyRadius.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                _Swatch(basemap: basemap),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(basemap.label, style: EddyText.bodyStrong(c)),
                          if (locked) ...[
                            const SizedBox(width: 8),
                            const _Tag(label: 'Soon'),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(basemap.blurb, style: EddyText.small(c)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 22,
                  child: selected
                      ? Icon(Icons.check, size: 20, color: c.brand)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A hint of what the layer looks like. Built from the neutral palette only —
/// the hazard range is reserved for hazard state and never appears in chrome.
class _Swatch extends StatelessWidget {
  final Basemap basemap;

  const _Swatch({required this.basemap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (top, bottom) = switch (basemap) {
      Basemap.plain => (c.green, c.water),
      Basemap.satellite => (c.brand, c.ink),
      Basemap.os => (c.land, c.green),
    };
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(EddyRadius.sm),
        border: Border.all(color: c.line),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;

  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.line),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: EddyText.ui,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.06 * 10,
          color: c.ink2,
        ),
      ),
    );
  }
}
