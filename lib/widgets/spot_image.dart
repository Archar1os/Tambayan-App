// lib/widgets/spot_image.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class SpotImage extends StatelessWidget {
  final String imagePath; // can be a file path OR a network URL OR empty
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String fallbackEmoji;

  const SpotImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackEmoji = '☕',
  });

  bool get _isLocalFile =>
      imagePath.isNotEmpty &&
      !imagePath.startsWith('http') &&
      !imagePath.startsWith('https');

  bool get _isNetworkUrl =>
      imagePath.startsWith('http://') || imagePath.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    Widget image;

    if (_isLocalFile) {
      final file = File(imagePath);
      if (file.existsSync()) {
        image = Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _placeholder(),
        );
      } else {
        image = _placeholder();
      }
    } else if (_isNetworkUrl) {
      image = Image.network(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return _loading();
        },
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    } else {
      image = _placeholder();
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }

  Widget _placeholder() => Container(
        width: width,
        height: height,
        color: AppColors.surfaceAlt,
        child: Center(
          child: Text(fallbackEmoji,
              style: TextStyle(fontSize: (height ?? 60) * 0.5)),
        ),
      );

  Widget _loading() => Container(
        width: width,
        height: height,
        color: AppColors.shimmerBase,
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: AppColors.primary),
          ),
        ),
      );
}
