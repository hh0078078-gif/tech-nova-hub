import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool glow;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 18,
    this.glow = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: glow
            ? [
                const BoxShadow(
                  color: AppColors.purpleGlow,
                  blurRadius: 22,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              hoverColor: AppColors.purplePrimary.withOpacity(0.08),
              splashColor: AppColors.purplePrimary.withOpacity(0.14),
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  color: AppColors.glassSurface,
                  borderRadius: radius,
                  border: Border.all(color: AppColors.glassBorder, width: 1.1),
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
