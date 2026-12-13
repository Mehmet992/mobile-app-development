import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../components/smart_image.dart';
import '../models/cart_item.dart';
import '../models/product_variant.dart';
import '../models/products_model.dart';
import '../theme/app_theme.dart';
import 'cart_screen.dart';

class ProductDetailArgs {
  final Data findProduct;
  final List<CartItem> cartItems;
  final Set<int> favoriteIds;
  final bool preferLocalAssets;
  final String heroTagPrefix;
  final VoidCallback? onFavoritesChanged;

  const ProductDetailArgs({
    required this.findProduct,
    required this.cartItems,
    required this.favoriteIds,
    this.preferLocalAssets = false,
    this.heroTagPrefix = 'discover',
    this.onFavoritesChanged,
  });
}

class ProductDetailScreen extends StatefulWidget {
  static const String routeName = '/product-detail';

  final Data findProduct;
  final List<CartItem> cartItems;
  final Set<int> favoriteIds;
  final bool preferLocalAssets;
  final String heroTagPrefix;
  final VoidCallback? onFavoritesChanged;

  const ProductDetailScreen({
    super.key,
    required this.findProduct,
    required this.cartItems,
    required this.favoriteIds,
    this.preferLocalAssets = false,
    this.heroTagPrefix = 'discover',
    this.onFavoritesChanged,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final ProductVariantSpec _variantSpec;
  int _selectedColorIndex = 0;
  int _selectedOptionIndex = 0;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _variantSpec = ProductVariantCatalog.forProduct(widget.findProduct);
  }

  bool get _isFavorite =>
      widget.findProduct.id != null &&
      widget.favoriteIds.contains(widget.findProduct.id);

  double get _unitPrice =>
      widget.findProduct.numericPrice +
      _variantSpec.options[_selectedOptionIndex].priceDelta;

  double get _totalPrice => _unitPrice * _quantity;

  void _toggleFavorite() {
    final id = widget.findProduct.id;
    if (id == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (widget.favoriteIds.contains(id)) {
        widget.favoriteIds.remove(id);
      } else {
        widget.favoriteIds.add(id);
      }
    });
    widget.onFavoritesChanged?.call();
  }

  void _addToCart() {
    final selectedColor = _variantSpec.colors[_selectedColorIndex];
    final selectedOption = _variantSpec.options[_selectedOptionIndex];

    HapticFeedback.mediumImpact();
    setState(() {
      addOrIncrementCartItem(
        widget.cartItems,
        CartItem(
          product: widget.findProduct,
          selectedColor: selectedColor,
          selectedOption: selectedOption,
          quantity: _quantity,
        ),
      );
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Added ${_quantity}x ${widget.findProduct.name} (${selectedColor.name})',
          ),
          duration: const Duration(milliseconds: 2200),
          persist: false,
          backgroundColor: const Color(0xFF1F1F24),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'View Cart',
            textColor: Colors.amberAccent,
            onPressed: () {
              Navigator.pushNamed(
                context,
                CartScreen.routeName,
                arguments: CartScreenArgs(
                  cartItems: widget.cartItems,
                  preferLocalAssets: widget.preferLocalAssets,
                ),
              ).then((_) {
                if (mounted) setState(() {});
              });
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final product = widget.findProduct;
    final specs = product.specs;
    final selectedColor = _variantSpec.colors[_selectedColorIndex];
    final heroTag =
        '${widget.heroTagPrefix}-product-image-${product.id ?? product.name}';

    return Scaffold(
      backgroundColor: colors.scaffold,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                // Mobil tarzı büyük ürün görseli + yüzen geri & favori butonları
                SliverAppBar(
                  expandedHeight: 320,
                  pinned: true,
                  backgroundColor: colors.scaffold,
                  surfaceTintColor: colors.scaffold,
                  elevation: 0,
                  leadingWidth: 64,
                  leading: Padding(
                    padding: const EdgeInsets.only(left: 14, top: 6, bottom: 6),
                    child: CircleAvatar(
                      backgroundColor: colors.card.withValues(alpha: 0.9),
                      child: IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: colors.textPrimary,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(
                        right: 14,
                        top: 6,
                        bottom: 6,
                      ),
                      child: CircleAvatar(
                        backgroundColor: colors.card.withValues(alpha: 0.9),
                        child: IconButton(
                          icon: Icon(
                            _isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 20,
                            color: _isFavorite
                                ? Colors.redAccent
                                : colors.textPrimary,
                          ),
                          onPressed: _toggleFavorite,
                        ),
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Hero(
                      tag: heroTag,
                      child: SmartImage(
                        networkUrl: product.image,
                        localAssetPath: product.fallbackAssetPath,
                        preferLocal: widget.preferLocalAssets,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Kategori & Seçili Renk Rozeti
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.muted,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _variantSpec.category,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.muted,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: selectedColor.color,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.isDark
                                            ? Colors.white30
                                            : Colors.black26,
                                        width: 0.6,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    selectedColor.name,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Ürün Adı + Dinamik Fiyat
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name ?? '',
                                    style: TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textPrimary,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    product.tagline ?? '',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              ProductVariantCatalog.formatPrice(_unitPrice),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        // Renk Seçici (Color Swatches)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Finish (${_variantSpec.colors.length} ${_variantSpec.colors.length == 1 ? 'color' : 'colors'})',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              selectedColor.name,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          children: List.generate(
                            _variantSpec.colors.length,
                            (index) {
                              final colorOption = _variantSpec.colors[index];
                              final isSelected = index == _selectedColorIndex;
                              final isLight =
                                  colorOption.color.computeLuminance() > 0.72;
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _selectedColorIndex = index);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? colors.actionBg
                                          : Colors.transparent,
                                      width: 2.2,
                                    ),
                                  ),
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: colorOption.color,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.isDark
                                            ? Colors.white.withValues(
                                                alpha: 0.25,
                                              )
                                            : Colors.black.withValues(
                                                alpha: 0.16,
                                              ),
                                      ),
                                    ),
                                    child: isSelected
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: 18,
                                            color: isLight
                                                ? Colors.black87
                                                : Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Depolama / Boyut / Paket Seçici
                        if (_variantSpec.options.length > 1) ...[
                          const SizedBox(height: 22),
                          Text(
                            _variantSpec.optionTitle,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: List.generate(
                              _variantSpec.options.length,
                              (index) {
                                final option = _variantSpec.options[index];
                                final isSelected =
                                    index == _selectedOptionIndex;
                                final deltaText = option.priceDelta > 0
                                    ? '  +${ProductVariantCatalog.formatPrice(option.priceDelta)}'
                                    : '';
                                return ChoiceChip(
                                  label: Text('${option.label}$deltaText'),
                                  selected: isSelected,
                                  showCheckmark: false,
                                  onSelected: (_) {
                                    HapticFeedback.selectionClick();
                                    setState(
                                      () => _selectedOptionIndex = index,
                                    );
                                  },
                                  selectedColor: colors.actionBg,
                                  backgroundColor: colors.muted,
                                  labelStyle: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? colors.actionFg
                                        : colors.textPrimary,
                                  ),
                                  side: BorderSide.none,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),

                        // Description
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.description ?? '',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: colors.textSecondary,
                            height: 1.55,
                          ),
                        ),

                        // Specifications
                        if (specs != null && specs.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          Text(
                            'Specifications',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: specs.entries.map((entry) {
                              return Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(
                                    right: entry.key == specs.keys.last ? 0 : 8,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.muted,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.key.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textSecondary,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${entry.value}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Alt Sabit Aksiyon Çubuğu: Adet Stepper + Add to Cart
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: BoxDecoration(
                color: colors.scaffold,
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: Row(
                children: [
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: colors.muted,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _quantity > 1
                              ? () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _quantity--);
                                }
                              : null,
                          icon: const Icon(Icons.remove_rounded, size: 19),
                        ),
                        Text(
                          '$_quantity',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        IconButton(
                          onPressed: _quantity < 10
                              ? () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _quantity++);
                                }
                              : null,
                          icon: const Icon(Icons.add_rounded, size: 19),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _addToCart,
                      icon: Icon(
                        Icons.shopping_bag_outlined,
                        color: colors.actionFg,
                        size: 20,
                      ),
                      label: Text(
                        'Add · ${ProductVariantCatalog.formatPrice(_totalPrice)}',
                        style: TextStyle(
                          color: colors.actionFg,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.actionBg,
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
