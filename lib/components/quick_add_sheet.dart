import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/cart_item.dart';
import '../models/product_variant.dart';
import '../models/products_model.dart';
import '../theme/app_theme.dart';
import 'smart_image.dart';

/// Mobil e-ticaret deneyimi için ürün kartındaki (+) butonundan açılan
/// hızlı renk, depolama/opsiyon ve adet seçimi Modal Bottom Sheet'i.
class QuickAddSheet extends StatefulWidget {
  final Data product;
  final bool preferLocalAssets;
  final ValueChanged<CartItem> onAddToCart;

  const QuickAddSheet({
    super.key,
    required this.product,
    this.preferLocalAssets = false,
    required this.onAddToCart,
  });

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  late final ProductVariantSpec _spec;
  int _selectedColorIndex = 0;
  int _selectedOptionIndex = 0;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _spec = ProductVariantCatalog.forProduct(widget.product);
  }

  double get _unitPrice =>
      widget.product.numericPrice +
      _spec.options[_selectedOptionIndex].priceDelta;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final selectedColor = _spec.colors[_selectedColorIndex];
    final selectedOption = _spec.options[_selectedOptionIndex];
    final total = _unitPrice * _quantity;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bottom Sheet Tutamacı
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Ürün Özeti
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SmartImage(
                    networkUrl: widget.product.image,
                    localAssetPath: widget.product.fallbackAssetPath,
                    preferLocal: widget.preferLocalAssets,
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.name ?? '',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${selectedColor.name} · ${selectedOption.label}',
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ProductVariantCatalog.formatPrice(_unitPrice),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Renk Seçimi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Color',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  selectedColor.name,
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: List.generate(_spec.colors.length, (index) {
                final option = _spec.colors[index];
                final isSelected = index == _selectedColorIndex;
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
                        color:
                            isSelected ? colors.actionBg : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: option.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.isDark
                              ? Colors.white.withValues(alpha: 0.24)
                              : Colors.black.withValues(alpha: 0.16),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),

            // Depolama / Opsiyon Seçimi
            if (_spec.options.length > 1) ...[
              const SizedBox(height: 18),
              Text(
                _spec.optionTitle,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_spec.options.length, (index) {
                  final opt = _spec.options[index];
                  final isSelected = index == _selectedOptionIndex;
                  final deltaLabel = opt.priceDelta > 0
                      ? ' (+${ProductVariantCatalog.formatPrice(opt.priceDelta)})'
                      : '';
                  return ChoiceChip(
                    label: Text('${opt.label}$deltaLabel'),
                    selected: isSelected,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedOptionIndex = index);
                    },
                    selectedColor: colors.actionBg,
                    backgroundColor: colors.muted,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? colors.actionFg : colors.textPrimary,
                    ),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }),
              ),
            ],

            const SizedBox(height: 20),

            // Adet Seçici + Sepete Ekle Butonu
            Row(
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
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      widget.onAddToCart(
                        CartItem(
                          product: widget.product,
                          selectedColor: selectedColor,
                          selectedOption: selectedOption,
                          quantity: _quantity,
                        ),
                      );
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.actionBg,
                      foregroundColor: colors.actionFg,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Add to Cart · ${ProductVariantCatalog.formatPrice(total)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
