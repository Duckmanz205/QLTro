import 'package:flutter/material.dart';

/// Centers auth content in a constrained container on wider screens while keeping mobile edge-to-edge.
class ResponsiveAuthWrapper extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final bool wrapInCardOnDesktop;

  const ResponsiveAuthWrapper({
    super.key,
    required this.child,
    this.maxWidth = 480,
    this.wrapInCardOnDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return child;
        }

        Widget content = ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        );

        if (wrapInCardOnDesktop) {
          content = Container(
            margin: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: content,
          );
        }

        return Center(child: content);
      },
    );
  }
}

