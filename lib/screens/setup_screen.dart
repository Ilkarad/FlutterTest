import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/clothing_item.dart';
import '../services/wardrobe_service.dart';
import 'home_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final WardrobeService _wardrobeService = WardrobeService();
  final ImagePicker _picker = ImagePicker();
  final List<ClothingItem> _tempWardrobe = [];
  bool _isLoading = false;

  Future<void> _addClothingItem() async {
    final ImageSource? source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final XFile? image = await _picker.pickImage(source: source);
    if (image == null) return;

    if (!mounted) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClothingDetailsScreen(imagePath: image.path),
      ),
    );

    if (result != null && result is ClothingItem) {
      setState(() {
        _tempWardrobe.add(result);
      });
    }
  }

  Future<void> _finishSetup() async {
    if (_tempWardrobe.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one clothing item'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      for (var item in _tempWardrobe) {
        await _wardrobeService.addClothingItem(item);
      }
      await _wardrobeService.setFirstLaunchComplete();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Your Wardrobe'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Icon(Icons.checkroom, size: 64, color: Colors.purple),
                      const SizedBox(height: 16),
                      const Text(
                        'Add Your Clothes',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Take photos of all your clothes so we can help you create perfect outfits!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Items added: ${_tempWardrobe.length}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _tempWardrobe.isEmpty
                      ? const Center(
                          child: Text(
                            'No items yet.\nTap the + button to add clothes!',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: _tempWardrobe.length,
                          itemBuilder: (context, index) {
                            final item = _tempWardrobe[index];
                            return Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(item.imagePath),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _tempWardrobe.removeAt(index);
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _addClothingItem,
                          icon: const Icon(Icons.add_a_photo),
                          label: const Text('Add Item'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      if (_tempWardrobe.isNotEmpty) ...[
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _finishSetup,
                            icon: const Icon(Icons.check),
                            label: const Text('Finish'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.all(16),
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class ClothingDetailsScreen extends StatefulWidget {
  final String imagePath;

  const ClothingDetailsScreen({super.key, required this.imagePath});

  @override
  State<ClothingDetailsScreen> createState() => _ClothingDetailsScreenState();
}

class _ClothingDetailsScreenState extends State<ClothingDetailsScreen> {
  ClothingType _selectedType = ClothingType.top;
  final Set<Season> _selectedSeasons = {Season.allSeasons};
  final Set<Occasion> _selectedOccasions = {Occasion.casual};

  void _saveItem() async {
    final wardrobeService = WardrobeService();
    final savedPath = await wardrobeService.saveImage(widget.imagePath);

    final item = ClothingItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      imagePath: savedPath,
      type: _selectedType,
      seasons: _selectedSeasons.toList(),
      occasions: _selectedOccasions.toList(),
      addedDate: DateTime.now(),
    );

    if (!mounted) return;
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clothing Details'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(widget.imagePath),
                  height: 250,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Type',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ClothingType.values.map((type) {
                return ChoiceChip(
                  label: Text(_getTypeName(type)),
                  selected: _selectedType == type,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedType = type);
                    }
                  },
                  selectedColor: Colors.purple,
                  labelStyle: TextStyle(
                    color: _selectedType == type ? Colors.white : Colors.black,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text(
              'Seasons',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: Season.values.map((season) {
                return FilterChip(
                  label: Text(_getSeasonName(season)),
                  selected: _selectedSeasons.contains(season),
                  onSelected: (selected) {
                    setState(() {
                      if (season == Season.allSeasons && selected) {
                        _selectedSeasons.clear();
                        _selectedSeasons.add(Season.allSeasons);
                      } else if (selected) {
                        _selectedSeasons.remove(Season.allSeasons);
                        _selectedSeasons.add(season);
                      } else {
                        _selectedSeasons.remove(season);
                        if (_selectedSeasons.isEmpty) {
                          _selectedSeasons.add(Season.allSeasons);
                        }
                      }
                    });
                  },
                  selectedColor: Colors.purple.shade200,
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text(
              'Occasions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: Occasion.values.map((occasion) {
                return FilterChip(
                  label: Text(_getOccasionName(occasion)),
                  selected: _selectedOccasions.contains(occasion),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedOccasions.add(occasion);
                      } else if (_selectedOccasions.length > 1) {
                        _selectedOccasions.remove(occasion);
                      }
                    });
                  },
                  selectedColor: Colors.purple.shade200,
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveItem,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save Item', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTypeName(ClothingType type) {
    switch (type) {
      case ClothingType.top:
        return 'Top';
      case ClothingType.bottom:
        return 'Bottom';
      case ClothingType.shoes:
        return 'Shoes';
      case ClothingType.outerwear:
        return 'Outerwear';
      case ClothingType.accessory:
        return 'Accessory';
    }
  }

  String _getSeasonName(Season season) {
    switch (season) {
      case Season.spring:
        return 'Spring';
      case Season.summer:
        return 'Summer';
      case Season.fall:
        return 'Fall';
      case Season.winter:
        return 'Winter';
      case Season.allSeasons:
        return 'All Seasons';
    }
  }

  String _getOccasionName(Occasion occasion) {
    switch (occasion) {
      case Occasion.casual:
        return 'Casual';
      case Occasion.formal:
        return 'Formal';
      case Occasion.sport:
        return 'Sport';
      case Occasion.business:
        return 'Business';
      case Occasion.party:
        return 'Party';
    }
  }
}
