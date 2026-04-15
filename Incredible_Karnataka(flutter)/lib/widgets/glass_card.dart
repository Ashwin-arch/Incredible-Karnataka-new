import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final bool hasGoldLeak;
  final bool useBlur;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 24.0, // Increased to match Stitch 'lg' scale
    this.onTap,
    this.hasGoldLeak = false,
    this.useBlur = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: useBlur 
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
              child: _buildBody(context),
            )
          : _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.glassBase(context),
        borderRadius: BorderRadius.circular(borderRadius),
        border: hasGoldLeak 
          ? const Border(
              top: BorderSide(color: AppColors.goldLeak, width: 1.5),
              left: BorderSide(color: AppColors.goldLeak, width: 1.5),
            )
          : null,
      ),
      child: child,
    );
  }
}
