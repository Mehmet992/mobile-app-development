# Mini Katalog Uygulaması

Software Persona Yazılım Geliştirme Programı (Hafta 4 — Mobil Uygulama Geliştirme) kapsamında **Flutter & Dart** kullanılarak geliştirilen mobil ürün kataloğu ve alışveriş sepeti uygulaması.

## Özellikler

- **Discover (Ana Sayfa):** 2 sütunlu `SliverGrid` ürün vitrini, canlı arama, yatay kategori filtre çipleri (`All`, `iPhone`, `Mac`, `iPad`, `Watch & Vision`, `Audio`), sıralama Bottom Sheet'i (`Sort`), aşağı çekip yenileme (`RefreshIndicator`) ve doğal kayan promo banner.
- **Varyant & Hızlı Sepete Ekleme:** Her ürün için gerçekçi renk paleti ve depolama/boyut seçenekleri (fiyat seçime göre anlık güncellenir), ürün kartlarından açılan **Quick Add Bottom Sheet** ve detay ekranında `SliverAppBar` + `Hero` geçişi, `Specifications` kartları ve adet seçici.
- **Favoriler & Karanlık Tema (`SharedPreferences`):** Favori ürünler ve Light/Dark Mode tercihi `SharedPreferences` ile cihazda kalıcı olarak saklanır; alt navigasyon çubuğundan (`Discover` · `Favorites` · `Cart`) anlık erişilir.
- **Sepet & Kupon Kodu:** Varyant bazlı satır takibi, satır içi adet artır/azalt, sola kaydırarak silme (`Dismissible` + `Undo`), indirim kodu desteği (`PERSONA10`, `STAJ15`, `WELCOME20`), **Order Summary Bottom Sheet** ve boş sepet görünümü.
- **Online + Offline Hibrit API & Cache:** `http` paketiyle `https://wantapi.com/products.php` üzerinden 5 dakikalık bellek önbelleğiyle veri çeker; internet olmadığında otomatik olarak yerel JSON (`assets/data/products.json`) ve yerel görsel assetlerine (`assets/images/`) geçiş yapar.

## Kullanılan Sürümler

- **Flutter:** `3.44.8` (Channel `stable`)
- **Dart:** `3.12.2`
- **Paketler:** `flutter` (`material.dart`), `http: ^1.6.0`, `shared_preferences: ^2.5.6`

## Klasör Yapısı

```text
lib/
├── main.dart                         # MaterialApp, ThemeMode ve Named Routes (onGenerateRoute)
├── theme/
│   └── app_theme.dart                # Light & Dark tema ve renk tokenları
├── models/
│   ├── products_model.dart           # ProductModel, Meta, Data (fromJson / toJson)
│   ├── product_variant.dart          # Ürün renk & depolama/boyut varyant kataloğu
│   └── cart_item.dart                # Varyant ve adet bazlı sepet öğesi modeli
├── services/
│   ├── api_service.dart              # Canlı HTTP API + 5 dk cache + yerel JSON fallback
│   └── local_storage_service.dart    # SharedPreferences (favoriler & tema tercihi)
├── components/
│   ├── smart_image.dart              # Network -> Local Asset otomatik yedekli görsel
│   ├── product_card_tile.dart        # Favori, renk önizleme ve (+) hızlı ekleme kartı
│   ├── quick_add_sheet.dart          # Hızlı renk/opsiyon/adet Bottom Sheet'i
│   ├── mini_card_tile.dart           # Varyant rozetli ve adet seçicili sepet satırı
│   └── empty_cart_box.dart           # Boş sepet görünümü
└── views/
    ├── home_screen.dart              # Discover, kategori/sıralama ve alt navigasyon
    ├── favorites_screen.dart         # Kalıcı favoriler ekranı
    ├── product_detail_screen.dart    # Ürün detayı, renk/opsiyon, specs ve adet
    └── cart_screen.dart              # Sepet, swipe-to-delete, kupon kodu ve checkout
```

## Çalıştırma Adımları

1. Depoyu klonlayın:
   ```bash
   git clone https://github.com/Mehmet992/mobile-app-development.git
   cd mobile-app-development
   ```
2. Bağımlılıkları yükleyin:
   ```bash
   flutter pub get
   ```
3. Bir Android emülatörü (ör. `Pixel_8`) veya fiziksel cihaz başlatıp uygulamayı çalıştırın:
   ```bash
   flutter emulators --launch Pixel_8
   flutter run
   ```
4. Test ve kod analizini çalıştırmak için:
   ```bash
   dart analyze
   flutter test
   ```

## Ekran Görüntüleri

### Temel Uygulama Ekranları

| Discover (Light) | Discover (Dark) | Ürün Detayı | Dolu Sepet | Boş Sepet |
| :---: | :---: | :---: | :---: | :---: |
| ![Discover Light](screenshots/homePage_white.png) | ![Discover Dark](screenshots/homePage.png) | ![Product Detail](screenshots/productDetail.png) | ![Cart](screenshots/cart.png) | ![Empty Cart](screenshots/emptyCart.png) |

### Ekstra Özellikler (Favoriler, Arama, Sıralama & Kupon Kodu)

| Favoriler (Dark) | Canlı Arama | Fiyata Göre Sıralama | Kupon İndirimi (`PERSONA10`) |
| :---: | :---: | :---: | :---: |
| ![Favorites](screenshots/favourites.png) | ![Search Product](screenshots/searchProduct.png) | ![Sort Low to High](screenshots/priceLowToHigh.png) | ![Applied Discount](screenshots/appliedDiscount.png) |
