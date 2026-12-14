# SSS Trading — Mobile Storefront (Flutter)

A production-style **Flutter** mobile app for *SSS Trading*, a direct-manufacturer
Indian bridal saree store — full shopping flow from browsing to live order tracking,
powered by the same REST backend that runs the [SSS Trading website](https://sss-trading.vercel.app).

> **Resume line:** *Built a cross-platform e-commerce Flutter app (product catalogue,
> persistent cart, checkout, order tracking) consuming a live REST API, with a
> brand-matched design system (wine/gold/cream, Playfair Display + Poppins).*

---

## Features

| Area | What it does |
| --- | --- |
| **Home** | Hero banner, live search, category filter chips, 2-column product grid (60+ designs), trust strip, testimonials |
| **Product Detail** | Gallery with discount/Bridal-Pick badges, price block with savings, quantity stepper, craft chips, expandable Description / Fabric / Shipping sections, related products, sticky buy bar |
| **Cart** | Persistent cart (survives app restarts), quantity editing, gift-packing notice, totals with free shipping |
| **Checkout** | Validated form (10-digit phone, 6-digit PIN), gift packing (+₹30), UPI / COD / Card selection, order summary, live `POST /api/orders` |
| **Order Tracking** | Lookup by **Order ID** or **phone number** (phone returns *all* orders), live timeline (placed → processing → shipped → delivered) with timestamps and status pills |
| **About / Contact** | Manufacturer-direct story, ₹6,000 vs ₹1,649 price comparison, craft cards, contact form, FAQ |
| **Extras** | WhatsApp deep-links (`wa.me/919942272799`) on every product, tel: calling, gold announcement bar, pull-to-refresh, loading skeletons, error + empty states |

## Tech stack

- **Flutter 3.x / Dart 3** — Material 3, single-activity, `android` platform target
- **State:** `provider` (`CartProvider` + `ChangeNotifier`)
- **Persistence:** `shared_preferences` (cart JSON)
- **HTTP:** `http` against `https://sss-trading-backend.onrender.com`
- **Fonts:** `google_fonts` — *Playfair Display* (headlines) + *Poppins* (body)
- **Formatting:** `intl` (`₹` en-IN grouping)
- **Launcher:** `url_launcher` (WhatsApp / tel)

## Architecture

```
lib/
├── main.dart                    # Provider root + MaterialApp theme
├── theme/app_theme.dart         # Design tokens (wine #8B0A50, gold #D4A574, cream #FFF8F0) + shared Ui helpers
├── models/                      # Product, Order, OrderItem, TimelineStep (JSON mappers)
├── services/api_service.dart    # REST client: products, categories, orders, tracking, image-URL builder
├── providers/cart_provider.dart # Cart state + local persistence
├── screens/                     # Home, ProductDetail, Cart, Checkout, OrderTracking, About, Contact, MainShell (bottom nav)
└── widgets/                     # ProductCard, badges, skeletons
```

### Backend API contract used

```
GET  /api/products?category=&search=   → [{id, name, price, original_price, image_url, ...}]
GET  /api/products/:id                 → product
GET  /api/categories                   → ["Sarees", ...]
POST /api/orders                       → {success, order_id, total_amount}
GET  /api/track/:orderId               → order + items + timeline
GET  /api/track/phone/:phone           → {orders: [...]}
```

Relative `image_url` values (`/saree-images/saree-N.jpeg`) are prefixed with the
backend base URL by `ApiService.imageUrl()`.

## Getting started

```bash
flutter pub get
flutter analyze          # 0 issues
flutter test             # model unit tests
flutter run              # debug on device/emulator
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

Requirements: Flutter 3.x SDK, Android SDK 36, JDK 17.

## Project highlights

- **Clean analyze:** `flutter analyze` → *No issues found* (deprecations proactively fixed)
- **Defensive parsing:** every API response is validated with typed error surfaces
  (network failure, 404, malformed JSON) and user-facing retry UI
- **Design system parity:** tokens mirror the web app's Tailwind theme so brand
  stays consistent across platforms
- **Portfolio-ready:** no secrets in the repo — the API base URL is the only config

## Store contact

Phone / WhatsApp: **+91 99422 72799** · Tamil Nadu, India
