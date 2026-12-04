import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

enum AppButtonVariant { primary, secondary, sos }

/// Token-styled button with the six FDR states: default, hover, pressed
/// (scale 0.98), focus-visible (ring), disabled (40% opacity) and loading
/// (spinner, taps ignored, size unchanged).
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.icon,
    this.height = Tokens.sizeButtonPrimary,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final IconData? icon;
  final double height;
  final bool expand;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final (bg, fg, border) = switch (widget.variant) {
      AppButtonVariant.primary => (c.primary, c.onPrimary, c.primary),
      AppButtonVariant.secondary => (c.card, c.text, c.border),
      AppButtonVariant.sos => (c.sos, c.onSos, c.sos),
    };
    final textStyle = Theme.of(context).textTheme.labelLarge!.copyWith(color: fg);
    final child = widget.loading
        ? SizedBox.square(
            dimension: Tokens.sizeIcon,
            child: CircularProgressIndicator(strokeWidth: Tokens.borderFocus, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: fg, size: Tokens.sizeIcon),
                const SizedBox(width: Tokens.spaceSm),
              ],
              Flexible(child: Text(widget.label, style: textStyle, textAlign: TextAlign.center)),
            ],
          );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.loading ? '${widget.label}, loading' : widget.label,
      excludeSemantics: true,
      child: Opacity(
        opacity: widget.onPressed == null ? Tokens.disabledOpacity : 1,
        child: FocusableActionDetector(
          enabled: _enabled,
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          onShowHoverHighlight: (v) => setState(() => _hovered = v),
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed?.call())},
          mouseCursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
          child: GestureDetector(
            onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
            onTap: _enabled ? widget.onPressed : null,
            child: AnimatedScale(
              scale: _pressed ? Tokens.pressedScale : 1,
              duration: Tokens.motionFast,
              child: AnimatedContainer(
                duration: Tokens.motionFast,
                height: widget.height,
                width: widget.expand ? double.infinity : null,
                padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceXl),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _hovered ? Color.alphaBlend(fg.withValues(alpha: 0.06), bg) : bg,
                  borderRadius: BorderRadius.circular(Tokens.radiusButton),
                  border: Border.all(
                    color: _focused ? c.focusRing : border,
                    width: _focused ? Tokens.borderFocus : Tokens.borderControl,
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
