import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/map/basemap.dart';
import '../../../core/theme/eddy_colors.dart';
import '../../../core/theme/eddy_text.dart';
import '../../../core/theme/eddy_theme.dart';
import '../../../domain/controllers/settings_controller.dart';
import '../../widgets/eddy_buttons.dart';

/// Minimal settings: appearance, wind units and the default map layer. Reached
/// from the avatar in the search bar — minimal chrome, no separate profile
/// screen.
Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => const SettingsSheet(),
  );
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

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
      padding: EdgeInsets.fromLTRB(20, 10, 20, 28 + bottomPad),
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
              Text('Settings', style: EddyText.sheetTitle(c)),
              const Spacer(),
              EddyCircleButton.close(
                  onPressed: () => Navigator.of(context).pop()),
            ],
          ),
          const SizedBox(height: 16),
          Text('APPEARANCE', style: EddyText.label(c)),
          const SizedBox(height: 8),
          Obx(() => _SegmentRow(
                options: const ['Light', 'Dark', 'System'],
                selectedIndex: switch (settings.themeMode.value) {
                  ThemeMode.light => 0,
                  ThemeMode.dark => 1,
                  ThemeMode.system => 2,
                },
                onSelect: (i) => settings.setThemeMode(
                    [ThemeMode.light, ThemeMode.dark, ThemeMode.system][i]),
              )),
          const SizedBox(height: 20),
          Text('WIND SPEED', style: EddyText.label(c)),
          const SizedBox(height: 8),
          Obx(() => _SegmentRow(
                options: const ['mph', 'knots'],
                selectedIndex: settings.windUnit.value.index,
                onSelect: (i) =>
                    settings.setWindUnit(WindUnit.values[i]),
              )),
          const SizedBox(height: 20),
          Text('MAP LAYER', style: EddyText.label(c)),
          const SizedBox(height: 8),
          Obx(() {
            // Same single value the map switcher writes to — picking here and
            // picking on the map are the same act.
            final options = BasemapMeta.selectable;
            final current = settings.basemap.value;
            return _SegmentRow(
              options: [for (final b in options) b.label],
              selectedIndex:
                  options.indexOf(current).clamp(0, options.length - 1),
              onSelect: (i) => settings.setBasemap(options[i]),
            );
          }),
          const SizedBox(height: 16),
          Text(
            'Tide in metres · distance in miles',
            style: EddyText.caption(c),
          ),
        ],
      ),
    );
  }
}

class _SegmentRow extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _SegmentRow({
    required this.options,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: kEddyMinHit,
              child: i == selectedIndex
                  ? FilledButton(
                      // Forwards to the real handler so re-selecting stays a
                      // harmless idempotent set, never a swallowed tap.
                      onPressed: () => onSelect(selectedIndex),
                      style: FilledButton.styleFrom(
                        backgroundColor: c.brand,
                        foregroundColor: c.brandInk,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(EddyRadius.sm),
                        ),
                        textStyle: EddyText.buttonSecondary(c, size: 14)
                            .copyWith(color: c.brandInk),
                      ),
                      child: Text(options[i]),
                    )
                  : OutlinedButton(
                      onPressed: () => onSelect(i),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.ink,
                        side: BorderSide(color: c.line),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(EddyRadius.sm),
                        ),
                        textStyle: EddyText.buttonSecondary(c, size: 14),
                      ),
                      child: Text(options[i]),
                    ),
            ),
          ),
        ],
      ],
    );
  }
}
