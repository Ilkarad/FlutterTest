import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../models/clothing_item.dart';

class WardrobeService {
  static const String _wardrobeKey = 'wardrobe_items';
  static const String _firstLaunchKey = 'first_launch';

  Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_firstLaunchKey) ?? true;
  }

  Future<void> setFirstLaunchComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstLaunchKey, false);
  }

  Future<List<ClothingItem>> getWardrobe() async {
    final prefs = await SharedPreferences.getInstance();
    final String? wardrobeJson = prefs.getString(_wardrobeKey);

    if (wardrobeJson == null) {
      return [];
    }

    final List<dynamic> decoded = json.decode(wardrobeJson);
    return decoded.map((item) => ClothingItem.fromJson(item)).toList();
  }

  Future<void> saveWardrobe(List<ClothingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_wardrobeKey, encoded);
  }

  Future<String> saveImage(String sourcePath) async {
    final directory = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${directory.path}/wardrobe_images');

    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final newPath = '${imagesDir.path}/$fileName';

    await File(sourcePath).copy(newPath);
    return newPath;
  }

  Future<void> addClothingItem(ClothingItem item) async {
    final wardrobe = await getWardrobe();
    wardrobe.add(item);
    await saveWardrobe(wardrobe);
  }

  Future<void> removeClothingItem(String id) async {
    final wardrobe = await getWardrobe();
    wardrobe.removeWhere((item) => item.id == id);
    await saveWardrobe(wardrobe);
  }

  Future<void> updateClothingItem(ClothingItem item) async {
    final wardrobe = await getWardrobe();
    final index = wardrobe.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      wardrobe[index] = item;
      await saveWardrobe(wardrobe);
    }
  }

  Season getCurrentSeason() {
    final month = DateTime.now().month;
    if (month >= 3 && month <= 5) return Season.spring;
    if (month >= 6 && month <= 8) return Season.summer;
    if (month >= 9 && month <= 11) return Season.fall;
    return Season.winter;
  }

  Future<Outfit?> suggestOutfit({Occasion? occasion}) async {
    final wardrobe = await getWardrobe();

    if (wardrobe.isEmpty) {
      return null;
    }

    final currentSeason = getCurrentSeason();

    // Filter items by season
    List<ClothingItem> seasonalItems = wardrobe.where((item) =>
      item.seasons.contains(currentSeason) ||
      item.seasons.contains(Season.allSeasons)
    ).toList();

    // If occasion is specified, filter by occasion
    if (occasion != null) {
      seasonalItems = seasonalItems.where((item) =>
        item.occasions.contains(occasion)
      ).toList();
    }

    // Separate items by type
    final tops = seasonalItems.where((item) => item.type == ClothingType.top).toList();
    final bottoms = seasonalItems.where((item) => item.type == ClothingType.bottom).toList();
    final shoes = seasonalItems.where((item) => item.type == ClothingType.shoes).toList();
    final outerwear = seasonalItems.where((item) => item.type == ClothingType.outerwear).toList();

    if (tops.isEmpty || bottoms.isEmpty || shoes.isEmpty) {
      return null; // Can't create a complete outfit
    }

    // Prioritize least recently worn items
    tops.sort((a, b) {
      if (a.lastWorn == null && b.lastWorn == null) return 0;
      if (a.lastWorn == null) return -1;
      if (b.lastWorn == null) return 1;
      return a.lastWorn!.compareTo(b.lastWorn!);
    });

    bottoms.sort((a, b) {
      if (a.lastWorn == null && b.lastWorn == null) return 0;
      if (a.lastWorn == null) return -1;
      if (b.lastWorn == null) return 1;
      return a.lastWorn!.compareTo(b.lastWorn!);
    });

    shoes.sort((a, b) {
      if (a.lastWorn == null && b.lastWorn == null) return 0;
      if (a.lastWorn == null) return -1;
      if (b.lastWorn == null) return 1;
      return a.lastWorn!.compareTo(b.lastWorn!);
    });

    final outfitItems = <ClothingItem>[
      tops.first,
      bottoms.first,
      shoes.first,
    ];

    // Add outerwear for fall and winter
    if ((currentSeason == Season.fall || currentSeason == Season.winter) && outerwear.isNotEmpty) {
      outerwear.sort((a, b) {
        if (a.lastWorn == null && b.lastWorn == null) return 0;
        if (a.lastWorn == null) return -1;
        if (b.lastWorn == null) return 1;
        return a.lastWorn!.compareTo(b.lastWorn!);
      });
      outfitItems.add(outerwear.first);
    }

    return Outfit(
      items: outfitItems,
      occasion: occasion ?? Occasion.casual,
      season: currentSeason,
    );
  }

  Future<void> markAsWorn(List<ClothingItem> items) async {
    final wardrobe = await getWardrobe();
    final now = DateTime.now();

    for (var item in items) {
      final index = wardrobe.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        wardrobe[index].lastWorn = now;
      }
    }

    await saveWardrobe(wardrobe);
  }
}
