import 'dart:ui';
import 'package:flutter/material.dart';

/// A frosted "glassmorphism" container: blurred backdrop + translucent
/// fill + soft border. Used for stat chips, the partner status pill, etc.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color tint;
  final double blurSigma;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
    this.tint = Colors.white,
    this.blurSigma = 14,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: tint.withOpacity(0.18),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: tint.withOpacity(0.35), width: 1.2),
          ),
          child: child,
        ),
      ),
    );
  }
}
