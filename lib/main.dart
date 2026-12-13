import 'package:flutter/material.dart';
import 'services/local_storage_service.dart';
import 'theme/app_theme.dart';
import 'views/cart_screen.dart';
import 'views/home_screen.dart';
import 'views/product_detail_screen.dart';

void main() {
  runApp(const MiniKatalogApp());
}

class MiniKatalogApp extends StatefulWidget {
  const MiniKatalogApp({super.key});

  @override
  State<MiniKatalogApp> createState() => _MiniKatalogAppState();
}

class _MiniKatalogAppState extends State<MiniKatalogApp> {
  final LocalStorageService _localStorageService = LocalStorageService();
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadSavedTheme();
  }

  Future<void> _loadSavedTheme() async {
    final savedDarkMode = await _localStorageService.getDarkMode();
    if (!mounted) return;
    setState(() {
      _isDarkMode = savedDarkMode;
    });
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    _localStorageService.saveDarkMode(_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Katalog',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (_) => HomeScreen(
                isDarkMode: _isDarkMode,
                onToggleTheme: _toggleTheme,
              ),
              settings: settings,
            );
          case ProductDetailScreen.routeName:
            final args = settings.arguments as ProductDetailArgs;
            return MaterialPageRoute(
              builder: (_) => ProductDetailScreen(
                findProduct: args.findProduct,
                cartItems: args.cartItems,
                favoriteIds: args.favoriteIds,
                preferLocalAssets: args.preferLocalAssets,
                heroTagPrefix: args.heroTagPrefix,
                onFavoritesChanged: args.onFavoritesChanged,
              ),
              settings: settings,
            );
          case CartScreen.routeName:
            final args = settings.arguments as CartScreenArgs;
            return MaterialPageRoute(
              builder: (_) => CartScreen(
                cartItems: args.cartItems,
                preferLocalAssets: args.preferLocalAssets,
              ),
              settings: settings,
            );
          default:
            return MaterialPageRoute(
              builder: (_) => HomeScreen(
                isDarkMode: _isDarkMode,
                onToggleTheme: _toggleTheme,
              ),
              settings: settings,
            );
        }
      },
    );
  }
}
