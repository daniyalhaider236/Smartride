import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// Token-styled surface card (FDR-0002: white card, hairline border, radius 20).
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(Tokens.spaceLg)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(Tokens.radiusCard),
        border: Border.all(color: c.border, width: Tokens.borderHairline),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
