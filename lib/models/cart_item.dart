import 'product_variant.dart';
import 'products_model.dart';

/// Sepetteki tek bir ürün satırını (ürün + seçili renk + seçili opsiyon + adet) temsil eder.
class CartItem {
  final Data product;
  final ProductColorOption selectedColor;
  final ProductConfigOption selectedOption;
  int quantity;

  CartItem({
    required this.product,
    required this.selectedColor,
    required this.selectedOption,
    this.quantity = 1,
  });

  /// Aynı ürünün aynı renk & opsiyon kombinasyonunu benzersiz tanımlar.
  String get variantKey =>
      '${product.id ?? product.name}_${selectedColor.name}_${selectedOption.label}';

  double get unitPrice => product.numericPrice + selectedOption.priceDelta;

  double get totalPrice => unitPrice * quantity;
}

/// Sepet listesinde aynı varyant varsa adedini artırır, yoksa yeni satır ekler.
void addOrIncrementCartItem(List<CartItem> cartItems, CartItem newItem) {
  final existingIndex = cartItems.indexWhere(
    (item) => item.variantKey == newItem.variantKey,
  );
  if (existingIndex != -1) {
    cartItems[existingIndex].quantity += newItem.quantity;
  } else {
    cartItems.add(newItem);
  }
}

/// Sepetteki toplam ürün adedini döndürür.
int totalCartQuantity(List<CartItem> cartItems) {
  return cartItems.fold<int>(0, (sum, item) => sum + item.quantity);
}
