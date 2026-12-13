import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product_variant.dart';
import '../models/products_model.dart';
import '../theme/app_theme.dart';
import 'smart_image.dart';

class ProductCardTile extends StatelessWidget {
  final Data findProduct;
  final bool preferLocalAssets;
  final bool isFavorite;
  final String heroTagPrefix;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onQuickAdd;

  const ProductCardTile({
    super.key,
    required this.findProduct,
    this.preferLocalAssets = false,
    required this.isFavorite,
    this.heroTagPrefix = 'discover',
    required this.onTap,
    required this.onToggleFavorite,
    required this.onQuickAdd,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final heroTag =
        '$heroTagPrefix-product-image-${findProduct.id ?? findProduct.name}';
    final variantSpec = ProductVariantCatalog.forProduct(findProduct);
    final previewColors = variantSpec.colors.take(5).toList();
    final extraColorCount = variantSpec.colors.length - previewColors.length;

    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
            boxShadow: colors.isDark
                ? null
                : [
                    BoxShadow(
                      blurRadius: 12,
                      color: Colors.black.withValues(alpha: 0.045),
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ürün Görseli + Favori Butonu
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: SmartImage(
                        networkUrl: findProduct.image,
                        localAssetPath: findProduct.fallbackAssetPath,
                        preferLocal: preferLocalAssets,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onToggleFavorite();
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: colors.card.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 6,
                                color: Colors.black.withValues(alpha: 0.14),
                              ),
                            ],
                          ),
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 18,
                            color: isFavorite
                                ? Colors.redAccent
                                : colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Alt Bilgi Alanı
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      findProduct.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      findProduct.tagline ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 7),

                    // Renk Önizleme Noktaları
                    Row(
                      children: [
                        ...previewColors.map(
                          (colorOption) => Container(
                            width: 11,
                            height: 11,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              color: colorOption.color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.isDark
                                    ? Colors.white.withValues(alpha: 0.25)
                                    : Colors.black.withValues(alpha: 0.18),
                                width: 0.8,
                              ),
                            ),
                          ),
                        ),
                        if (extraColorCount > 0)
                          Text(
                            '+$extraColorCount',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Fiyat + Hızlı Sepete Ekle (+) Butonu
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          findProduct.price ?? '',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            onQuickAdd();
                          },
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: colors.actionBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              size: 18,
                              color: colors.actionFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
