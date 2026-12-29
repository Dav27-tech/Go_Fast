import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

class GoFastPrimaryButton extends StatelessWidget {
  const GoFastPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 19),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    ),
  );
}

class GoFastSecondaryButton extends StatelessWidget {
  const GoFastSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 19), const SizedBox(width: 8)],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    ),
  );
}

class GoFastTextField extends StatelessWidget {
  const GoFastTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.prefixIcon,
    this.obscureText = false,
    this.textInputAction,
    this.onChanged,
    this.enabled = true,
  });
  final String label;
  final String? hint;
  final String? errorText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    obscureText: obscureText,
    onChanged: onChanged,
    enabled: enabled,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: errorText,
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
    ),
  );
}

class GoFastPhoneField extends StatelessWidget {
  const GoFastPhoneField({
    super.key,
    required this.controller,
    this.errorText,
    this.countryCode = '+243',
    this.onChanged,
  });
  final TextEditingController controller;
  final String countryCode;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    keyboardType: TextInputType.phone,
    textInputAction: TextInputAction.next,
    autofillHints: const [AutofillHints.telephoneNumber],
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 +()-]'))],
    decoration: InputDecoration(
      labelText: 'Numéro de téléphone',
      hintText: '991 234 567',
      errorText: errorText,
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 14, right: 10),
        child: Center(
          widthFactor: 1,
          child: Text(
            countryCode,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 64),
    ),
  );
}

class GoFastOtpField extends StatelessWidget {
  const GoFastOtpField({
    super.key,
    required this.controller,
    this.errorText,
    this.onChanged,
  });
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.done,
    autofillHints: const [AutofillHints.oneTimeCode],
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.titleLarge?.copyWith(letterSpacing: 12),
    maxLength: 6,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(
      labelText: 'Code de vérification',
      hintText: '••••••',
      counterText: '',
      errorText: errorText,
    ),
  );
}

class GoFastCard extends StatelessWidget {
  const GoFastCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

enum GoFastStatus { neutral, success, warning, error, info }

class GoFastStatusIndicator extends StatelessWidget {
  const GoFastStatusIndicator({
    super.key,
    required this.label,
    this.status = GoFastStatus.neutral,
  });
  final String label;
  final GoFastStatus status;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = switch (status) {
      GoFastStatus.success => (AppColors.success, AppColors.successSurface),
      GoFastStatus.warning => (AppColors.warning, AppColors.warningSurface),
      GoFastStatus.error => (AppColors.error, AppColors.errorSurface),
      GoFastStatus.info => (AppColors.primaryDark, AppColors.infoSurface),
      GoFastStatus.neutral => (AppColors.textMuted, AppColors.background),
    };
    return Semantics(
      label: 'Statut : $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: foreground),
        ),
      ),
    );
  }
}

class GoFastLoadingIndicator extends StatelessWidget {
  const GoFastLoadingIndicator({super.key, this.label = 'Chargement…'});
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: label,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 14),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    ),
  );
}

class GoFastEmptyState extends StatelessWidget {
  const GoFastEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });
  final String title;
  final String description;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}

class GoFastErrorMessage extends StatelessWidget {
  const GoFastErrorMessage({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        border: Border.all(color: AppColors.error.withValues(alpha: .25)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.error),
            ),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    ),
  );
}

class GoFastAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GoFastAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showBrand = false,
  });
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBrand;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: showBrand
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Image.asset(
                  'assets/brand/gofast-logo.png',
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
            ],
          )
        : Text(title),
    leading: leading,
    actions: actions,
  );
}

class GoFastAvatar extends StatelessWidget {
  const GoFastAvatar({super.key, this.name, this.imageUrl, this.size = 44});
  final String? name;
  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Semantics(
      label: name == null ? 'Profil' : 'Profil de $name',
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: AppColors.infoSurface,
        foregroundImage: imageUrl == null ? null : NetworkImage(imageUrl!),
        child: imageUrl == null
            ? Text(
                initials.isEmpty ? '?' : initials,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: AppColors.primaryDark),
              )
            : null,
      ),
    );
  }
}

class GoFastNavigationBar extends StatelessWidget {
  const GoFastNavigationBar({
    super.key,
    required this.destinations,
    required this.index,
    required this.onSelect,
  });
  final List<NavigationDestination> destinations;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: index,
    onDestinationSelected: onSelect,
    destinations: destinations,
  );
}

Future<bool?> showGoFastConfirmation({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Confirmer',
  String cancelLabel = 'Annuler',
  bool destructive = false,
}) => showDialog<bool>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(title),
    content: Text(message),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(cancelLabel),
      ),
      FilledButton(
        style: destructive
            ? FilledButton.styleFrom(backgroundColor: AppColors.error)
            : null,
        onPressed: () => Navigator.pop(context, true),
        child: Text(confirmLabel),
      ),
    ],
  ),
);

Future<T?> showGoFastBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: isScrollControlled,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: AppColors.surface,
  builder: builder,
);
