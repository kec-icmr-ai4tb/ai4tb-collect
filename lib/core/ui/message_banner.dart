import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

/// A red box with an icon and a plain-language message. Tappable when [onTap] is given.
class MessageBanner extends StatelessWidget {
  const MessageBanner({super.key, required this.icon, required this.text, this.onTap, this.actionLabel});

  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.field + 2);
    return Rise(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Material(
          color: AppColors.badSoft,
          shape: RoundedRectangleBorder(side: const BorderSide(color: AppColors.bad, width: 1.5), borderRadius: radius),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(icon, color: AppColors.bad, size: 30),
                    const SizedBox(width: 12),
                    Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.ink))),
                    if (actionLabel != null) ...[
                      const SizedBox(width: 8),
                      Text(actionLabel!, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.bad, fontSize: 17)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
