import 'dart:io';
import 'package:flutter/material.dart';
import '../models/clothing_item.dart';
import '../services/wardrobe_service.dart';
import 'wardrobe_screen.dart';
import 'outfit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WardrobeService _wardrobeService = WardrobeService();
  bool _isLoading = false;
  int _wardrobeCount = 0;

  @override
  void initState() {
    super.initState();
    _loadWardrobeCount();
  }

  Future<void> _loadWardrobeCount() async {
    final wardrobe = await _wardrobeService.getWardrobe();
    setState(() {
      _wardrobeCount = wardrobe.length;
    });
  }

  Future<void> _suggestOutfit({Occasion? occasion}) async {
    setState(() => _isLoading = true);

    try {
      final outfit = await _wardrobeService.suggestOutfit(occasion: occasion);

      if (!mounted) return;

      if (outfit == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot create an outfit. Please add more clothes to your wardrobe.'),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OutfitScreen(outfit: outfit),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showOccasionDialog() async {
    final Occasion? selected = await showDialog<Occasion>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Occasion'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: Occasion.values.map((occasion) {
            return ListTile(
              title: Text(_getOccasionName(occasion)),
              onTap: () => Navigator.pop(context, occasion),
            );
          }).toList(),
        ),
      ),
    );

    if (selected != null) {
      _suggestOutfit(occasion: selected);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Outfit Helper'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.checkroom),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WardrobeScreen()),
              );
              _loadWardrobeCount();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.purple.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.checkroom,
                        size: 100,
                        color: Colors.purple,
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Welcome to Outfit Helper!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'You have $_wardrobeCount items in your wardrobe',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _suggestOutfit(),
                        icon: const Icon(Icons.auto_awesome, size: 28),
                        label: const Text(
                          'Suggest an Outfit',
                          style: TextStyle(fontSize: 18),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(20),
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _showOccasionDialog,
                        icon: const Icon(Icons.event, size: 28),
                        label: const Text(
                          'Suggest for Occasion',
                          style: TextStyle(fontSize: 18),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(20),
                          foregroundColor: Colors.purple,
                          side: const BorderSide(color: Colors.purple, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Icon(Icons.lightbulb_outline, color: Colors.amber, size: 32),
                            const SizedBox(height: 8),
                            const Text(
                              'How it works',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'We suggest outfits based on:\n'
                              '• Current season\n'
                              '• Items worn least recently\n'
                              '• Your selected occasion\n'
                              '• Complete outfit combinations',
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
