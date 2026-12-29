import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class PostImage extends StatelessWidget {
  const PostImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.fitWidth,
    this.alignment = Alignment.topCenter,
    this.width,
    this.height,
    this.placeholderHeight = 220,
  });

  final String imageUrl;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;
  final double placeholderHeight;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) {
      return _ImageMessage(
        height: placeholderHeight,
        message: 'This post has no image URL',
      );
    }

    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }
        return SizedBox(
          height: placeholderHeight,
          width: width ?? double.infinity,
          child: const Center(child: CircularProgressIndicator()),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return _ImageMessage(
          height: placeholderHeight,
          message: 'Could not load image',
        );
      },
    );
  }
}

class _ImageMessage extends StatelessWidget {
  const _ImageMessage({required this.height, required this.message});

  final double height;
  final String message;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Center(
        child: Text(
          message,
          style: GoogleFonts.manrope(
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
