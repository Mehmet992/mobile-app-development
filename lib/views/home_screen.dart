import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../components/product_card_tile.dart';
import '../components/quick_add_sheet.dart';
import '../components/smart_image.dart';
import '../models/cart_item.dart';
import '../models/product_variant.dart';
import '../models/products_model.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'product_detail_screen.dart';

enum ProductSortOption {
  featured('Featured'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low'),
  nameAZ('Name: A to Z');

  final String label;
  const ProductSortOption(this.label);
}

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();
  final LocalStorageService localStorageService = LocalStorageService();
  final TextEditingController searchController = TextEditingController();

  List<Data> allProduct = [];
  final List<CartItem> cartItems = [];
  final Set<int> favoriteIds = {};

  int _currentTabIndex = 0;
  String selectedCategory = 'All';
  ProductSortOption sortOption = ProductSortOption.featured;
  String searchQuery = '';
  bool isLoading = false;
  bool isOfflineMode = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadSavedFavorites();
    loadProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedFavorites() async {
    final saved = await localStorageService.getFavoriteIds();
    if (!mounted) return;
    setState(() {
      favoriteIds
        ..clear()
        ..addAll(saved);
    });
  }

  void _persistFavorites() {
    localStorageService.saveFavoriteIds(favoriteIds);
  }

  Future<void> loadProducts({bool forceRefresh = false}) async {
    try {
      setState(() {
        isLoading = allProduct.isEmpty;
        errorMessage = '';
      });

      final result = await apiService.fetchProducts(forceRefresh: forceRefresh);
      log(
        'Ürünler yüklendi (${result.model.data?.length ?? 0} adet, '
        'cache=${result.isFromCache}, offlineFallback=${result.isFromLocalFallback})',
      );

      if (!mounted) return;
      setState(() {
        allProduct = result.model.data ?? [];
        isOfflineMode = result.isFromLocalFallback;
      });
    } catch (e) {
      log('Ürünler yüklenirken hata oluştu: $e');
      if (!mounted) return;
      setState(() {
        errorMessage = 'Failed to load products';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _toggleFavorite(Data product) {
    final id = product.id;
    if (id == null) return;
    setState(() {
      if (favoriteIds.contains(id)) {
        favoriteIds.remove(id);
      } else {
        favoriteIds.add(id);
      }
    });
    _persistFavorites();
  }

  void _openProductDetail(Data product, {String heroTagPrefix = 'discover'}) {
    Navigator.pushNamed(
      context,
      ProductDetailScreen.routeName,
      arguments: ProductDetailArgs(
        findProduct: product,
        cartItems: cartItems,
        favoriteIds: favoriteIds,
        preferLocalAssets: isOfflineMode,
        heroTagPrefix: heroTagPrefix,
        onFavoritesChanged: _persistFavorites,
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openQuickAddSheet(Data product) {
    final colors = AppColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => QuickAddSheet(
        product: product,
        preferLocalAssets: isOfflineMode,
        onAddToCart: (newItem) {
          setState(() {
            addOrIncrementCartItem(cartItems, newItem);
          });
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  'Added ${newItem.quantity}x ${newItem.product.name} (${newItem.selectedColor.name})',
                ),
                duration: const Duration(milliseconds: 2200),
                persist: false,
                backgroundColor: const Color(0xFF1F1F24),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                action: SnackBarAction(
                  label: 'Cart',
                  textColor: Colors.amberAccent,
                  onPressed: () {
                    setState(() => _currentTabIndex = 2);
                  },
                ),
              ),
            );
        },
      ),
    );
  }

  void _openSortBottomSheet() {
    final colors = AppColors.of(context);
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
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
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                const SizedBox(height: 16),
                Text(
                  'Sort By',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: sheetColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                ...ProductSortOption.values.map((option) {
                  final isSelected = option == sortOption;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      option.label,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: sheetColors.textPrimary,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: sheetColors.actionBg,
                          )
                        : null,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => sortOption = option);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Data> _computeFilteredProducts() {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final filtered = allProduct.where((product) {
      if (selectedCategory != 'All') {
        final productCategory = ProductVariantCatalog.forProduct(
          product,
        ).category;
        if (productCategory != selectedCategory) return false;
      }
      if (normalizedQuery.isEmpty) return true;
      final name = (product.name ?? '').toLowerCase();
      final tagline = (product.tagline ?? '').toLowerCase();
      return name.contains(normalizedQuery) ||
          tagline.contains(normalizedQuery);
    }).toList();

    switch (sortOption) {
      case ProductSortOption.featured:
        break;
      case ProductSortOption.priceLowToHigh:
        filtered.sort((a, b) => a.numericPrice.compareTo(b.numericPrice));
      case ProductSortOption.priceHighToLow:
        filtered.sort((a, b) => b.numericPrice.compareTo(a.numericPrice));
      case ProductSortOption.nameAZ:
        filtered.sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));
    }

    return filtered;
  }

  Widget _buildDiscoverTab() {
    final colors = AppColors.of(context);
    final filteredProducts = _computeFilteredProducts();
    final isSorted = sortOption != ProductSortOption.featured;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Üst Başlık, Tema Geçişi ve Sıralama Butonu
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Discover',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Find your perfect device.',
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        widget.onToggleTheme();
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.muted,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          colors.isDark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          size: 20,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _openSortBottomSheet,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: isSorted ? colors.actionBg : colors.muted,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              size: 18,
                              color:
                                  isSorted ? colors.actionFg : colors.textPrimary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Sort',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSorted
                                    ? colors.actionFg
                                    : colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Canlı Arama Kutusu
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: colors.muted,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller: searchController,
                style: TextStyle(color: colors.textPrimary),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search products',
                  hintStyle: TextStyle(color: colors.textSecondary),
                  border: InputBorder.none,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: colors.textSecondary,
                  ),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: colors.textSecondary,
                          ),
                          onPressed: () {
                            searchController.clear();
                            setState(() => searchQuery = '');
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Yatay Kaydırılabilir Kategori Çipleri
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: ProductVariantCatalog.categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = ProductVariantCatalog.categories[index];
                final isSelected = category == selectedCategory;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => selectedCategory = category);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? colors.actionBg : colors.muted,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color:
                            isSelected ? colors.actionFg : colors.textPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (isOfflineMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.amber.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.wifi_off_rounded,
                      size: 16,
                      color: colors.isDark
                          ? Colors.amber.shade300
                          : Colors.amber.shade900,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Offline mode — local catalog active',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.isDark
                              ? Colors.amber.shade200
                              : Colors.amber.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => loadProducts(forceRefresh: true),
                      child: Text(
                        'Retry',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: colors.isDark
                              ? Colors.amber.shade300
                              : Colors.amber.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 10),

          // Kaydırılabilir Banner + 2 Sütunlu Ürün Izgarası (CustomScrollView)
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              errorMessage,
                              style: TextStyle(color: colors.textSecondary),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => loadProducts(forceRefresh: true),
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => loadProducts(forceRefresh: true),
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            if (searchQuery.isEmpty &&
                                selectedCategory == 'All')
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    2,
                                    16,
                                    14,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: SmartImage(
                                      networkUrl: ApiService.bannerUrl,
                                      localAssetPath:
                                          ApiService.localBannerAssetPath,
                                      preferLocal: isOfflineMode,
                                      width: double.infinity,
                                      height: 86,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),

                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  10,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${filteredProducts.length} ${filteredProducts.length == 1 ? 'device' : 'devices'}',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                    if (isSorted)
                                      Text(
                                        sortOption.label,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),

                            if (filteredProducts.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: Text(
                                    'No devices found',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            else
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  20,
                                ),
                                sliver: SliverGrid(
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.64,
                                  ),
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final findProduct =
                                          filteredProducts[index];
                                      final isFav = findProduct.id != null &&
                                          favoriteIds.contains(findProduct.id);
                                      return ProductCardTile(
                                        findProduct: findProduct,
                                        preferLocalAssets: isOfflineMode,
                                        isFavorite: isFav,
                                        onTap: () =>
                                            _openProductDetail(findProduct),
                                        onToggleFavorite: () =>
                                            _toggleFavorite(findProduct),
                                        onQuickAdd: () =>
                                            _openQuickAddSheet(findProduct),
                                      );
                                    },
                                    childCount: filteredProducts.length,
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

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final favoriteProducts = allProduct
        .where((p) => p.id != null && favoriteIds.contains(p.id))
        .toList();
    final cartTotalQty = totalCartQuantity(cartItems);

    return Scaffold(
      backgroundColor: colors.scaffold,
      body: IndexedStack(
        index: _currentTabIndex,
        children: [
          _buildDiscoverTab(),
          FavoritesScreen(
            favoriteProducts: favoriteProducts,
            preferLocalAssets: isOfflineMode,
            onOpenProduct: (p) =>
                _openProductDetail(p, heroTagPrefix: 'favorites'),
            onToggleFavorite: _toggleFavorite,
            onQuickAdd: _openQuickAddSheet,
            onExplorePressed: () => setState(() => _currentTabIndex = 0),
          ),
          CartScreen(
            cartItems: cartItems,
            preferLocalAssets: isOfflineMode,
            isEmbeddedTab: true,
            onCartChanged: () => setState(() {}),
            onExplorePressed: () => setState(() => _currentTabIndex = 0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTabIndex,
        onDestinationSelected: (index) {
          HapticFeedback.selectionClick();
          setState(() => _currentTabIndex = index);
        },
        backgroundColor: colors.card,
        surfaceTintColor: colors.card,
        indicatorColor: colors.muted,
        height: 68,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: favoriteIds.isNotEmpty,
              label: Text('${favoriteIds.length}'),
              child: const Icon(Icons.favorite_outline_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: favoriteIds.isNotEmpty,
              label: Text('${favoriteIds.length}'),
              child: const Icon(Icons.favorite_rounded),
            ),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartTotalQty > 0,
              label: Text('$cartTotalQty'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartTotalQty > 0,
              label: Text('$cartTotalQty'),
              child: const Icon(Icons.shopping_bag_rounded),
            ),
            label: 'Cart',
          ),
        ],
      ),
    );
  }
}
