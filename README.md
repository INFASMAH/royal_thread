# Royal Thread — Premium Fashion App

A complete Flutter mobile application built for university assignment (Phase 1: UI/UX + Frontend only).

---

## 🎨 Design System — Golden Stitch

| Token | Value |
|-------|-------|
| Primary | `#4B0082` Deep Indigo Purple |
| Accent | `#C9A227` Royal Gold |
| Secondary | `#2E1A47` Dark Plum |
| Background | `#F6F3FA` Soft Lavender White |
| Text Main | `#1A1A1A` |
| Text Secondary | `#6E6E6E` |

---

## 📱 Screens

1. **Splash Screen** — Animated logo + brand name with scale + fade
2. **Login Screen** — Email/password form with validation
3. **Register Screen** — Full registration form
4. **Home Screen** — Search bar, hero banner, categories grid, featured products
5. **Product Listing** — Grid/list toggle, category filter chips
6. **Product Detail** — Hero animation, size/color picker, add to cart
7. **Cart Screen** — Swipe-to-dismiss, quantity controls, order summary
8. **Checkout Screen** — Order summary, delivery details, card/COD payment
9. **Profile Screen** — View/edit profile, order history, logout

---

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart SDK ≥ 3.0.0
- Android Studio / VS Code with Flutter plugin

### Steps

```bash
# 1. Navigate to project folder
cd royal_thread

# 2. Install dependencies
flutter pub get

# 3. Run on device or emulator
flutter run

# 4. Build APK (optional)
flutter build apk --release
```

---

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `provider` | State management (Cart + Auth) |
| `google_fonts` | Cormorant Garamond + Jost fonts |
| `cached_network_image` | Efficient image loading |
| `flutter_rating_bar` | Star ratings on product detail |
| `badges` | Cart count badge on bottom nav |
| `animations` | Page transition helpers |

---

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point + providers
├── models/
│   ├── product.dart             # Product & CartItem models
│   └── user_model.dart          # User model
├── providers/
│   ├── cart_provider.dart       # Cart state (add/remove/qty)
│   └── auth_provider.dart       # Auth state (login/register/logout)
├── services/
│   └── product_service.dart     # 18 dummy products across 5 categories
├── screens/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── product_listing_screen.dart
│   ├── product_detail_screen.dart
│   ├── cart_screen.dart
│   ├── checkout_screen.dart     # includes OrderSuccessScreen
│   └── profile_screen.dart
├── widgets/
│   └── common_widgets.dart      # ProductCard, PrimaryButton, RoyalTextField, etc.
└── utils/
    └── app_theme.dart           # AppColors + AppTheme
```

---

## ✨ Key Features

- **Hero animations** — Product image transitions from list → detail
- **Fade/slide page transitions** — Smooth navigation throughout
- **Button tap animations** — Scale effect on Add to Cart
- **Cart management** — Add, remove, update quantity, swipe to dismiss
- **Form validation** — All inputs validated before submission
- **Provider state** — Reactive UI updates across screens
- **Dummy data** — 18 products across Men, Women, Accessories, Shoes

---

## ⚠️ Notes

- Phase 1: Frontend only — no Firebase or backend
- All product images load from Unsplash CDN (requires internet)
- Cart and auth state are in-memory (cleared on restart)
