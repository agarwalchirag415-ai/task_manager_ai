import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/theme_controller.dart';

class ThemeSheet extends ConsumerWidget {
  const ThemeSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const ThemeSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeControllerProvider);
    final theme = Theme.of(context);

    Widget tile({
      required IconData icon,
      required String label,
      required String subtitle,
      required ThemeMode mode,
    }) {
      final selected = current == mode;
      return ListTile(
        leading: Icon(icon),
        title: Text(label, style: theme.textTheme.titleMedium),
        subtitle: Text(subtitle),
        trailing: selected
            ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
            : const Icon(Icons.radio_button_unchecked),
        onTap: () async {
          await ref.read(themeControllerProvider.notifier).setMode(mode);
          if (context.mounted) Navigator.of(context).pop();
        },
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.xl,
                0,
                AppSizes.xl,
                AppSizes.sm,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Appearance',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            tile(
              icon: Icons.brightness_auto_outlined,
              label: 'System',
              subtitle: 'Follow device setting',
              mode: ThemeMode.system,
            ),
            tile(
              icon: Icons.light_mode_outlined,
              label: 'Light',
              subtitle: 'Classic light theme',
              mode: ThemeMode.light,
            ),
            tile(
              icon: Icons.dark_mode_outlined,
              label: 'Dark',
              subtitle: 'Easy on the eyes',
              mode: ThemeMode.dark,
            ),
          ],
        ),
      ),
    );
  }
}
