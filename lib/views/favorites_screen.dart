import 'package:flutter/material.dart';
import '../components/product_card_tile.dart';
import '../models/products_model.dart';
import '../theme/app_theme.dart';

class FavoritesScreen extends StatelessWidget {
  final List<Data> favoriteProducts;
  final bool preferLocalAssets;
  final ValueChanged<Data> onOpenProduct;
  final ValueChanged<Data> onToggleFavorite;
  final ValueChanged<Data> onQuickAdd;
  final VoidCallback onExplorePressed;

  const FavoritesScreen({
    super.key,
    required this.favoriteProducts,
    this.preferLocalAssets = false,
    required this.onOpenProduct,
    required this.onToggleFavorite,
    required this.onQuickAdd,
    required this.onExplorePressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          favoriteProducts.isNotEmpty
              ? 'Favorites (${favoriteProducts.length})'
              : 'Favorites',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
        backgroundColor: colors.scaffold,
        surfaceTintColor: colors.scaffold,
        elevation: 0,
      ),
      body: favoriteProducts.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: colors.muted,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.favorite_border_rounded,
                        size: 44,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'No favorites yet',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the heart icon on any device to save it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: onExplorePressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.actionBg,
                        foregroundColor: colors.actionFg,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Browse Devices',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.64,
              ),
              itemCount: favoriteProducts.length,
              itemBuilder: (context, index) {
                final product = favoriteProducts[index];
                return ProductCardTile(
                  findProduct: product,
                  preferLocalAssets: preferLocalAssets,
                  isFavorite: true,
                  heroTagPrefix: 'favorites',
                  onTap: () => onOpenProduct(product),
                  onToggleFavorite: () => onToggleFavorite(product),
                  onQuickAdd: () => onQuickAdd(product),
                );
              },
            ),
    );
  }
}
