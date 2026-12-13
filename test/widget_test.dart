import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_katalog/main.dart';
import 'package:mini_katalog/models/cart_item.dart';
import 'package:mini_katalog/models/product_variant.dart';
import 'package:mini_katalog/models/products_model.dart';
import 'package:mini_katalog/views/cart_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('ProductModel parses JSON and computes numeric price accurately', () {
    final sampleJson = {
      'status': 'success',
      'meta': {'title': 'Demo', 'count': 1},
      'data': [
        {
          'id': 20,
          'name': 'HomePod Mini',
          'tagline': 'Color-pop.',
          'description': 'Smart speaker.',
          'price': '\$99',
          'currency': 'USD',
          'image': 'https://wantapi.com/assets/images/homepod_mini.png',
          'specs': {
            'size': '3.3 inches',
            'audio': '360-degree',
            'colors': '5 colors',
          },
        },
      ],
    };

    final model = ProductModel.fromJson(sampleJson);
    expect(model.status, 'success');
    final product = model.data!.first;
    expect(product.numericPrice, 99.0);
    expect(product.fallbackAssetPath, 'assets/images/products/product_20.png');

    final variantSpec = ProductVariantCatalog.forProduct(product);
    expect(variantSpec.colors.length, 5);
    expect(variantSpec.category, 'Audio');
  });

  test('CartItem merges identical variants and separates different colors', () {
    final product = Data(id: 20, name: 'HomePod Mini', price: '\$99');
    final spec = ProductVariantCatalog.forProduct(product);
    final cart = <CartItem>[];

    addOrIncrementCartItem(
      cart,
      CartItem(
        product: product,
        selectedColor: spec.colors[0],
        selectedOption: spec.options[0],
        quantity: 2,
      ),
    );
    addOrIncrementCartItem(
      cart,
      CartItem(
        product: product,
        selectedColor: spec.colors[0],
        selectedOption: spec.options[0],
        quantity: 1,
      ),
    );
    addOrIncrementCartItem(
      cart,
      CartItem(
        product: product,
        selectedColor: spec.colors[1],
        selectedOption: spec.options[0],
        quantity: 1,
      ),
    );

    expect(cart.length, 2);
    expect(cart[0].quantity, 3);
    expect(cart[1].quantity, 1);
    expect(totalCartQuantity(cart), 4);
  });

  testWidgets('Discover screen renders navigation bar, search, and categories', (
    tester,
  ) async {
    await tester.pumpWidget(const MiniKatalogApp());
    expect(find.text('Discover'), findsWidgets);
    expect(find.text('Search products'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('iPhone'), findsOneWidget);
  });

  testWidgets('CartScreen shows clean empty state without demo payment notice', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CartScreen(
          cartItems: <CartItem>[],
          preferLocalAssets: true,
        ),
      ),
    );
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Add items to start shopping'), findsOneWidget);
    expect(find.textContaining('no real payment'), findsNothing);
  });

  testWidgets('CartScreen applies PERSONA10 promo code discount accurately', (
    tester,
  ) async {
    final product = Data(id: 1, name: 'iPhone 15 Pro', price: '\$1,000');
    final spec = ProductVariantCatalog.forProduct(product);
    final items = [
      CartItem(
        product: product,
        selectedColor: spec.colors[0],
        selectedOption: spec.options[0],
        quantity: 1,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: CartScreen(
          cartItems: items,
          preferLocalAssets: true,
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'PERSONA10');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.text('PERSONA10 applied (-10%)'), findsOneWidget);
    expect(find.text('-\$100'), findsOneWidget);
    expect(find.text('\$900'), findsOneWidget);
  });
}
