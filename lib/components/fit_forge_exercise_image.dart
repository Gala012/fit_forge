import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../main.dart';
class FitForgeExerciseImage extends StatelessWidget {
  const FitForgeExerciseImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.placeholderIconSize,
  });
  final String path;
  final BoxFit fit;
  final double? placeholderIconSize;
  @override
  Widget build(BuildContext context) {
    final iconSize = placeholderIconSize ?? 36.w;
    if (path.isEmpty) {
      return _placeholder(iconSize);
    }
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => _placeholder(iconSize),
      );
    }
    final file = File(path);
    if (!file.existsSync()) {
      return _placeholder(iconSize);
    }
    return Image.file(
      file,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => _placeholder(iconSize),
    );
  }
  Widget _placeholder(double iconSize) {
    return Center(
      child: Icon(
        Icons.fitness_center,
        color: exerciseImagePlaceholderIconColor,
        size: iconSize,
      ),
    );
  }
}
class FitForgeExerciseSquareThumb extends StatelessWidget {
  const FitForgeExerciseSquareThumb({
    super.key,
    required this.size,
    required this.borderRadius,
    this.imageUrl,
    this.placeholderIconSize,
  });
  final double size;
  final double borderRadius;
  final String? imageUrl;
  final double? placeholderIconSize;
  @override
  Widget build(BuildContext context) {
    final iconSz = placeholderIconSize ?? 22.w;
    final path = imageUrl;
    if (path != null && path.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: exerciseImageBackdropColor),
              FitForgeExerciseImage(
                path: path,
                fit: BoxFit.cover,
                placeholderIconSize: iconSz,
              ),
            ],
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: size,
        height: size,
        color: surfaceColor,
        child: Center(
          child: Icon(
            Icons.fitness_center,
            color: textSecondary,
            size: iconSz,
          ),
        ),
      ),
    );
  }
}
