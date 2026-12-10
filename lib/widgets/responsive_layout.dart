import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

const desktopLayoutBreakpoint = 900.0;

class ResponsiveSplitLayout extends StatelessWidget {
  const ResponsiveSplitLayout({
    super.key,
    required this.child,
    this.image = 'assets/images/onboarding1.jpg',
  });

  final Widget child;
  final String image;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < desktopLayoutBreakpoint) return child;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 6,
              child: Image.asset(
                image,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) =>
                    const ColoredBox(color: AppColors.background),
              ),
            ),
            Expanded(flex: 5, child: child),
          ],
        );
      },
    );
  }
}

/// Centers content with a clean [maxWidth] on Web/Tablet while staying
/// full-width on mobile viewports.
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 680,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    return Align(alignment: Alignment.topCenter, child: content);
  }
}
