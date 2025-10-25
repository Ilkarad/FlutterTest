# Outfit Helper

An Android app built with Flutter to help you choose the perfect outfit every day!

## Features

- **First-Time Setup**: On first launch, users are prompted to take photos of all their clothes
- **Smart Outfit Suggestions**: The app suggests complete outfits based on:
  - Current season (Spring, Summer, Fall, Winter)
  - Items worn least recently (rotates through your entire wardrobe)
  - Occasion (Casual, Formal, Sport, Business, Party)
  - Complete outfit combinations (top, bottom, shoes, and outerwear when appropriate)

- **Wardrobe Management**:
  - View all clothing items in a grid layout
  - Filter by clothing type (Top, Bottom, Shoes, Outerwear, Accessory)
  - Add new items with camera or gallery
  - Delete items with long press
  - Track when items were last worn

- **Occasion-Based Suggestions**: If unsure about what occasion you're dressing for, the app can ask you to specify

## How It Works

1. **Add Your Clothes**: Take photos of each clothing item and categorize them by:
   - Type (Top, Bottom, Shoes, Outerwear, Accessory)
   - Seasons (Spring, Summer, Fall, Winter, All Seasons)
   - Occasions (Casual, Formal, Sport, Business, Party)

2. **Get Suggestions**: Request an outfit suggestion and the app will:
   - Consider the current season
   - Prioritize items you haven't worn recently
   - Create a complete outfit
   - Show you what to wear with photos

3. **Track Usage**: Mark outfits as worn to help the algorithm rotate through your wardrobe

## Technical Details

- **Platform**: Android (API 21+)
- **Framework**: Flutter
- **Storage**: Local storage using SharedPreferences and Path Provider
- **Features**: Camera integration, Image picker, Grid layouts

## App Structure

```
lib/
├── models/
│   └── clothing_item.dart      # Data models for clothing items and outfits
├── services/
│   └── wardrobe_service.dart   # Business logic and storage management
├── screens/
│   ├── setup_screen.dart       # First-time setup flow
│   ├── home_screen.dart        # Main dashboard
│   ├── outfit_screen.dart      # Outfit suggestion display
│   └── wardrobe_screen.dart    # Wardrobe management
└── main.dart                   # App entry point
```

## Building and Running

1. Ensure Flutter is installed on your system
2. Run `flutter pub get` to install dependencies
3. Connect an Android device or start an emulator
4. Run `flutter run` to build and install the app

## Dependencies

- `image_picker`: For camera and gallery access
- `shared_preferences`: For persistent local storage
- `path_provider`: For file system access
- `intl`: For date formatting
- `flutter_staggered_grid_view`: For grid layouts
