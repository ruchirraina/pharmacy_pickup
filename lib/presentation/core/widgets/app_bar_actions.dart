import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../features/auth/view_models/auth_view_model.dart';
import '../providers.dart';

/// App bar utility buttons for language switching, theme toggling, and sign-out.
class AppBarUtilityActions extends ConsumerWidget {
  const AppBarUtilityActions({
    this.showSignOut = true,
    super.key,
  });

  final bool showSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = ref.watch(themeModeControllerProvider);
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            platformBrightness == Brightness.dark);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: l10n.switchLanguage,
          child: TextButton(
            onPressed: () {
              ref.read(localeControllerProvider.notifier).toggleLocale();
            },
            child: Text(
              l10n.languageCodeBadge,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: l10n.toggleTheme,
          child: IconButton(
            tooltip: l10n.toggleTheme,
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () {
              ref
                  .read(themeModeControllerProvider.notifier)
                  .toggleTheme(platformBrightness);
            },
          ),
        ),
        if (showSignOut)
          Semantics(
            button: true,
            label: l10n.signOut,
            child: IconButton(
              tooltip: l10n.signOut,
              icon: const Icon(Icons.logout_outlined),
              onPressed: () => _confirmSignOut(context, ref, l10n),
            ),
          ),
      ],
    );
  }

  Future<void> _confirmSignOut(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.signOutConfirmTitle),
        content: Text(l10n.signOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authViewModelProvider.notifier).signOut();
    }
  }
}
