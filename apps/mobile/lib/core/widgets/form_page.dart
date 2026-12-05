import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// Standard single-task page: title, optional subtitle, content, and one
/// primary action pinned above the keyboard (FDR-0002: one dominant action).
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.action,
    this.error,
    this.showBack = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? action;
  final String? error;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    return Scaffold(
      appBar: showBack ? AppBar() : null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceXl, Tokens.spaceXl, Tokens.spaceLg),
                children: [
                  Text(title, style: t.headlineMedium),
                  if (subtitle != null) ...[
                    const SizedBox(height: Tokens.spaceSm),
                    Text(subtitle!, style: t.bodySmall),
                  ],
                  const SizedBox(height: Tokens.spaceXxl),
                  ...children,
                  if (error != null) ...[
                    const SizedBox(height: Tokens.spaceLg),
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        padding: const EdgeInsets.all(Tokens.spaceMd),
                        decoration: BoxDecoration(
                          color: c.warningSurface,
                          borderRadius: BorderRadius.circular(Tokens.radiusInner),
                        ),
                        child: Text(error!, style: t.bodyMedium!.copyWith(color: c.warningText)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (action != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, 0, Tokens.spaceXl, Tokens.spaceXl),
                child: action,
              ),
          ],
        ),
      ),
    );
  }
}
