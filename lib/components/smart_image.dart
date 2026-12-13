import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Önce ağ görselini (Image.network) dener; çevrimdışı modda veya ağ hatasında
/// otomatik olarak yerel asset görseline (Image.asset) düşer.
class SmartImage extends StatelessWidget {
  final String? networkUrl;
  final String? localAssetPath;
  final bool preferLocal;
  final double? width;
  final double? height;
  final BoxFit fit;

  const SmartImage({
    super.key,
    this.networkUrl,
    this.localAssetPath,
    this.preferLocal = false,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  Widget _buildFallbackPlaceholder(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: width,
      height: height,
      color: colors.muted,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: colors.textSecondary,
        size: 32,
      ),
    );
  }

  Widget _buildLocalAsset(BuildContext context) {
    if (localAssetPath == null || localAssetPath!.isEmpty) {
      return _buildFallbackPlaceholder(context);
    }
    return Image.asset(
      localAssetPath!,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) =>
          _buildFallbackPlaceholder(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final hasNetworkUrl = networkUrl != null && networkUrl!.trim().isNotEmpty;

    if (preferLocal || !hasNetworkUrl) {
      return _buildLocalAsset(context);
    }

    return Image.network(
      networkUrl!,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: width,
          height: height,
          color: colors.muted,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => _buildLocalAsset(context),
    );
  }
}
