import 'package:material_ui/material_ui.dart';

import '../i18n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'motion.dart';

/// PIN dots and a big 3×4 keypad. Calls [onComplete] once [length] digits are in;
/// the parent then clears the pad by changing [resetKey].
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.length,
    required this.onComplete,
    this.enabled = true,
    this.message,
    this.messageIsError = false,
    this.shake = 0,
    this.resetKey,
  });

  final int length;
  final ValueChanged<String> onComplete;
  final bool enabled;

  /// Shown under the dots, e.g. "Enter your 4-digit PIN" or "Wrong PIN · 3 tries left".
  final String? message;
  final bool messageIsError;

  /// Change to shake the dots (wrong PIN).
  final int shake;

  /// Change to empty the dots.
  final Object? resetKey;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _digits = '';

  @override
  void didUpdateWidget(PinPad old) {
    super.didUpdateWidget(old);
    if (old.resetKey != widget.resetKey || old.length != widget.length) _digits = '';
  }

  void _press(String digit) {
    if (!widget.enabled || _digits.length >= widget.length) return;
    setState(() => _digits += digit);
    if (_digits.length == widget.length) widget.onComplete(_digits);
  }

  void _delete() {
    if (!widget.enabled || _digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final message = widget.message;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: l10n.pinDigitsEntered('${_digits.length}', '${widget.length}'),
          child: Shake(
            trigger: widget.shake,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    child: Pop(trigger: i < _digits.length, child: _Dot(filled: i < _digits.length)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (message != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.messageIsError) ...[
                const Icon(Icons.error_rounded, color: AppColors.bad, size: 22),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: widget.messageIsError
                      ? text.bodyMedium?.copyWith(color: AppColors.bad, fontWeight: FontWeight.w700)
                      : text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                ),
              ),
            ],
          ),
        const SizedBox(height: 16),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['', '0', '<'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                for (final (i, key) in row.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: switch (key) {
                      '' => const SizedBox(height: 64),
                      '<' => _Key(
                        key: const ValueKey('pin_key_delete'),
                        onTap: widget.enabled ? _delete : null,
                        semantic: l10n.pinDelete,
                        child: const Icon(Icons.backspace_rounded, color: AppColors.inkSoft, size: 28),
                      ),
                      _ => _Key(
                        key: ValueKey('pin_key_$key'),
                        onTap: widget.enabled ? () => _press(key) : null,
                        child: Text(key, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: AppColors.ink)),
                      ),
                    },
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.off(context) ? Duration.zero : const Duration(milliseconds: 150),
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: filled ? AppColors.primary : Colors.transparent,
      border: Border.all(color: AppColors.primary, width: 2.5),
    ),
  );
}

class _Key extends StatelessWidget {
  const _Key({super.key, required this.onTap, required this.child, this.semantic});

  final VoidCallback? onTap;
  final Widget child;
  final String? semantic;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semantic,
    child: Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.button),
        side: const BorderSide(color: AppColors.lineStrong, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.button),
        onTap: onTap,
        child: SizedBox(height: 64, child: Center(child: child)),
      ),
    ),
  );
}
