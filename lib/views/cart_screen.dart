import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../components/empty_cart_box.dart';
import '../components/mini_card_tile.dart';
import '../models/cart_item.dart';
import '../models/product_variant.dart';
import '../theme/app_theme.dart';

class CartScreenArgs {
  final List<CartItem> cartItems;
  final bool preferLocalAssets;

  const CartScreenArgs({
    required this.cartItems,
    this.preferLocalAssets = false,
  });
}

class CartScreen extends StatefulWidget {
  static const String routeName = '/cart';

  final List<CartItem> cartItems;
  final bool preferLocalAssets;
  final bool isEmbeddedTab;
  final VoidCallback? onCartChanged;
  final VoidCallback? onExplorePressed;

  const CartScreen({
    super.key,
    required this.cartItems,
    this.preferLocalAssets = false,
    this.isEmbeddedTab = false,
    this.onCartChanged,
    this.onExplorePressed,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const Map<String, double> _promoCodes = {
    'PERSONA10': 0.10,
    'STAJ15': 0.15,
    'WELCOME20': 0.20,
  };

  final TextEditingController _promoController = TextEditingController();
  String? _appliedPromoCode;
  double _discountRate = 0.0;
  String? _promoError;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _notifyChanged() {
    setState(() {
      if (widget.cartItems.isEmpty) {
        _appliedPromoCode = null;
        _discountRate = 0.0;
        _promoError = null;
        _promoController.clear();
      }
    });
    widget.onCartChanged?.call();
  }

  void _applyPromoCode() {
    final code = _promoController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    final rate = _promoCodes[code];
    if (rate != null) {
      HapticFeedback.lightImpact();
      FocusScope.of(context).unfocus();
      setState(() {
        _appliedPromoCode = code;
        _discountRate = rate;
        _promoError = null;
      });
    } else {
      HapticFeedback.selectionClick();
      setState(() {
        _promoError = 'Invalid code. Try PERSONA10';
      });
    }
  }

  void _removePromoCode() {
    HapticFeedback.selectionClick();
    setState(() {
      _appliedPromoCode = null;
      _discountRate = 0.0;
      _promoError = null;
      _promoController.clear();
    });
  }

  void _removeWithUndo(CartItem removedItem, int index) {
    HapticFeedback.lightImpact();
    widget.cartItems.removeAt(index);
    _notifyChanged();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removedItem.product.name} removed from cart'),
          duration: const Duration(milliseconds: 2200),
          persist: false,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              final insertIndex = index.clamp(0, widget.cartItems.length);
              widget.cartItems.insert(insertIndex, removedItem);
              _notifyChanged();
            },
          ),
        ),
      );
  }

  Future<void> _showCheckoutSheet({
    required double subtotal,
    required double discountAmount,
    required double finalTotal,
    required int totalCount,
  }) async {
    final colors = AppColors.of(context);
    HapticFeedback.mediumImpact();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final sheetColors = AppColors.of(sheetContext);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: sheetColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Order Summary',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: sheetColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Items ($totalCount)',
                      style: TextStyle(color: sheetColors.textSecondary),
                    ),
                    Text(
                      ProductVariantCatalog.formatPrice(subtotal),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: sheetColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (discountAmount > 0 && _appliedPromoCode != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Discount ($_appliedPromoCode)',
                        style: TextStyle(color: Colors.green.shade600),
                      ),
                      Text(
                        '-${ProductVariantCatalog.formatPrice(discountAmount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.green.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Shipping',
                      style: TextStyle(color: sheetColors.textSecondary),
                    ),
                    Text(
                      'FREE',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.green.shade600,
                      ),
                    ),
                  ],
                ),
                Divider(height: 24, color: sheetColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: sheetColors.textPrimary,
                      ),
                    ),
                    Text(
                      ProductVariantCatalog.formatPrice(finalTotal),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: sheetColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(sheetContext, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: sheetColors.actionBg,
                    foregroundColor: sheetColors.actionFg,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Place Order',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !mounted) return;

    widget.cartItems.clear();
    _notifyChanged();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white),
              SizedBox(width: 10),
              Text('Order placed successfully!'),
            ],
          ),
          duration: const Duration(milliseconds: 2500),
          persist: false,
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final items = widget.cartItems;
    final totalCount = totalCartQuantity(items);
    final subtotal = items.fold<double>(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );
    final discountAmount = subtotal * _discountRate;
    final finalTotal = (subtotal - discountAmount).clamp(0.0, double.infinity);

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.isEmbeddedTab,
        title: Text(
          totalCount > 0 ? 'Cart ($totalCount)' : 'Cart',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                widget.cartItems.clear();
                _notifyChanged();
              },
              child: Text(
                'Clear',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
        backgroundColor: colors.scaffold,
        surfaceTintColor: colors.scaffold,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: items.isEmpty
              ? EmptyCartBox(
                  onExplorePressed: widget.onExplorePressed ??
                      (widget.isEmbeddedTab
                          ? null
                          : () => Navigator.pop(context)),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.only(top: 4, bottom: 12),
                        itemCount: items.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Dismissible(
                            key: ValueKey(item.variantKey),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            onDismissed: (_) => _removeWithUndo(item, index),
                            child: MiniCardTile(
                              item: item,
                              preferLocalAssets: widget.preferLocalAssets,
                              onIncrement: () {
                                if (item.quantity < 10) {
                                  item.quantity++;
                                  _notifyChanged();
                                }
                              },
                              onDecrement: () {
                                if (item.quantity > 1) {
                                  item.quantity--;
                                  _notifyChanged();
                                } else {
                                  _removeWithUndo(item, index);
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),

                    // Promo / Kupon Kodu Alanı
                    if (_appliedPromoCode != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.green.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.local_offer_rounded,
                              size: 18,
                              color: Colors.green.shade600,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '$_appliedPromoCode applied (-${(_discountRate * 100).round()}%)',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.green.shade600,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: _removePromoCode,
                              child: Icon(
                                Icons.close_rounded,
                                size: 19,
                                color: Colors.green.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: colors.muted,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: TextField(
                                    controller: _promoController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    onSubmitted: (_) => _applyPromoCode(),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Promo code (PERSONA10)',
                                      hintStyle: TextStyle(
                                        fontSize: 13.5,
                                        color: colors.textSecondary,
                                      ),
                                      prefixIcon: Icon(
                                        Icons.local_offer_outlined,
                                        size: 18,
                                        color: colors.textSecondary,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                height: 46,
                                child: ElevatedButton(
                                  onPressed: _applyPromoCode,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colors.actionBg,
                                    foregroundColor: colors.actionFg,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text(
                                    'Apply',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_promoError != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 6, top: 5),
                              child: Text(
                                _promoError!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),

                    const SizedBox(height: 12),

                    // Alt Özet ve Checkout Alanı
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      decoration: BoxDecoration(
                        color: colors.muted,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Subtotal ($totalCount ${totalCount == 1 ? 'item' : 'items'})',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: colors.textSecondary,
                                ),
                              ),
                              Text(
                                ProductVariantCatalog.formatPrice(subtotal),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          if (discountAmount > 0 &&
                              _appliedPromoCode != null) ...[
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Discount ($_appliedPromoCode)',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Colors.green.shade600,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '-${ProductVariantCatalog.formatPrice(discountAmount)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.green.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Shipping',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: colors.textSecondary,
                                ),
                              ),
                              Text(
                                'FREE',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.green.shade600,
                                ),
                              ),
                            ],
                          ),
                          Divider(height: 20, color: colors.border),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                              Text(
                                ProductVariantCatalog.formatPrice(finalTotal),
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => _showCheckoutSheet(
                        subtotal: subtotal,
                        discountAmount: discountAmount,
                        finalTotal: finalTotal,
                        totalCount: totalCount,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.actionBg,
                        foregroundColor: colors.actionFg,
                        minimumSize: const Size(double.infinity, 54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Checkout · ${ProductVariantCatalog.formatPrice(finalTotal)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
