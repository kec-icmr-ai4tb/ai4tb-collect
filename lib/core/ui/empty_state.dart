import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'illustrations.dart';
import 'motion.dart';

/// An empty list or a blocked action: a picture, one plain sentence and, if there is
/// something to do about it, one clear button.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.picture, required this.message, this.action, this.onAction, this.actionIcon});

  final Illustration picture;
  final String message;
  final String? action;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  @override
  Widget build(BuildContext context) => Rise(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IllustrationCard(child: IllustrationView(picture)),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.ink),
          ),
          if (action != null && onAction != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: onAction, icon: Icon(actionIcon ?? Icons.arrow_forward_rounded), label: Text(action!)),
          ],
        ],
      ),
    ),
  );
}
