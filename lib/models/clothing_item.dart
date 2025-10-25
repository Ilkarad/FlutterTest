import 'dart:convert';

enum ClothingType {
  top,
  bottom,
  shoes,
  outerwear,
  accessory,
}

enum Season {
  spring,
  summer,
  fall,
  winter,
  allSeasons,
}

enum Occasion {
  casual,
  formal,
  sport,
  business,
  party,
}

class ClothingItem {
  final String id;
  final String imagePath;
  final ClothingType type;
  final List<Season> seasons;
  final List<Occasion> occasions;
  final DateTime addedDate;
  DateTime? lastWorn;

  ClothingItem({
    required this.id,
    required this.imagePath,
    required this.type,
    required this.seasons,
    required this.occasions,
    required this.addedDate,
    this.lastWorn,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imagePath': imagePath,
      'type': type.index,
      'seasons': seasons.map((s) => s.index).toList(),
      'occasions': occasions.map((o) => o.index).toList(),
      'addedDate': addedDate.toIso8601String(),
      'lastWorn': lastWorn?.toIso8601String(),
    };
  }

  factory ClothingItem.fromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: json['id'],
      imagePath: json['imagePath'],
      type: ClothingType.values[json['type']],
      seasons: (json['seasons'] as List).map((s) => Season.values[s as int]).toList(),
      occasions: (json['occasions'] as List).map((o) => Occasion.values[o as int]).toList(),
      addedDate: DateTime.parse(json['addedDate']),
      lastWorn: json['lastWorn'] != null ? DateTime.parse(json['lastWorn']) : null,
    );
  }

  String toJsonString() => json.encode(toJson());

  factory ClothingItem.fromJsonString(String jsonString) =>
      ClothingItem.fromJson(json.decode(jsonString));
}

class Outfit {
  final List<ClothingItem> items;
  final Occasion occasion;
  final Season season;

  Outfit({
    required this.items,
    required this.occasion,
    required this.season,
  });

  bool hasType(ClothingType type) {
    return items.any((item) => item.type == type);
  }

  bool isComplete() {
    return hasType(ClothingType.top) &&
           hasType(ClothingType.bottom) &&
           hasType(ClothingType.shoes);
  }
}
