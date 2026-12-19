# FreshCart - Online Supermarket App

FreshCart is a Flutter mobile app for a supermarket. Customers browse products, search for items, add them to a cart and place orders for home delivery.

Final project for **Prof. Training In Mobile App Programming (CIT3200)**, AASTMT, by **Team 3:2AM**.

| | |
|---|---|
| ![Home](docs/screenshots/04_home.png) | ![Cart](docs/screenshots/09_cart.png) |
| ![Product details](docs/screenshots/07_details.png) | ![Order placed](docs/screenshots/13_order_success.png) |

## Features

- **Account:** register, log in, stay logged in, edit profile, log out
- **Browse:** 53 products in 9 categories, with discounts and sorting by price or name
- **Search:** results change while you type
- **Cart:** change quantities, remove products, see the delivery fee (free from EGP 500)
- **Checkout:** receiver, mobile number, address, delivery time and payment on delivery, all validated
- **Orders:** order history, order details, mark as received, cancel, order again
- **Favorites:** save products with the heart button
- **Works offline:** all data is saved on the phone

## Technologies

| Tool | Use |
|---|---|
| Flutter and Dart | The whole app |
| `setState()` | State management |
| `Navigator` | Moving between screens |
| `shared_preferences` | Saving accounts, carts and orders on the phone |
| `crypto` | Salted password hashing (SHA-256) |
| `material_ui` | The Material widgets. Since Flutter 3.47 this package replaces `package:flutter/material.dart` |

## Project structure

```
lib/
  main.dart      start of the app
  core/          theme, validators, text formatting
  data/          the list of products
  models/        Product, Order, OrderItem, AppUser
  services/      AuthService (accounts), ShopData (cart, favorites, orders)
  screens/       one file for each screen
  widgets/       parts used by more than one screen
test/            unit tests and full app tests
```

## Run the project

You need [Flutter](https://docs.flutter.dev/install) 3.50 or newer (Dart 3.14). For Android you also need the Android SDK.

```bash
flutter pub get
flutter run
```

Build an APK for an Android phone:

```bash
flutter build apk --release
```

The file is created at `build/app/outputs/flutter-apk/app-release.apk`.

## Use the app

1. Tap **Create account** and fill in the form.
2. Find a product with search or a category, then tap **+** to add it.
3. Open **Cart**, check the quantities and tap **Checkout**.
4. Enter the address, choose a delivery time and tap **Place order**.
5. Follow the order in the **Orders** tab.

## Test the code

```bash
flutter analyze
flutter test
```

## Limits

- Accounts and orders are stored only on the phone. There is no server, so no real store receives the orders.
- Products and prices are demonstration data. The prices are close to the Egyptian market in December 2026.
- The customer marks an order as received. There is no live tracking.

## Team 3:2AM

Amr Bassem Mostafa (team leader), Anas Mohamed Mostafa, Abdelrahman Mohamed Ahmed, Moaaz Walid Shawky, Mohamed Ahmed Mohamed

## Credits

The product photos are real photos with free licenses from Wikimedia Commons, Flickr and other free collections. The author and license of each photo are in [IMAGE_CREDITS.md](docs/IMAGE_CREDITS.md).
