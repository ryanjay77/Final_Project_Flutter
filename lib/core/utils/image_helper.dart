import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Renders network, blob (Web), base64 data URI, asset, or local file images safely across platforms.
class RecipeImageView extends StatelessWidget {
  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const RecipeImageView({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final path = imagePath.trim();
    final Widget content = _buildImageContent(context, path);

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: content,
      );
    }

    return content;
  }

  Widget _buildImageContent(BuildContext context, String path) {
    if (path.isEmpty) {
      return _buildPlaceholder(context);
    }

    // Network URLs and Flutter Web object URLs (from image_picker on Web)
    if (path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('blob:')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(context),
      );
    }

    // Base64 data URIs
    if (path.startsWith('data:image/')) {
      try {
        final commaIdx = path.indexOf(',');
        if (commaIdx != -1) {
          final bytes = base64Decode(path.substring(commaIdx + 1));
          return Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) =>
                _buildPlaceholder(context),
          );
        }
      } catch (_) {
        return _buildPlaceholder(context);
      }
    }

    // Bundled asset images
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(context),
      );
    }

    // Image.file is unsupported on Flutter Web; fall back gracefully to placeholder
    if (kIsWeb) {
      return _buildPlaceholder(context);
    }

    final file = File(path);
    return Image.file(
      file,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(context),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: width,
      height: height,
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
      child: Center(
        child: Icon(
          Icons.restaurant_menu_rounded,
          size: 40,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
