import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AffiliateOffer {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String affiliateUrl;
  final String category;
  final DateTime expiresAt;
  final String region;
  bool isActive;

  AffiliateOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.affiliateUrl,
    required this.category,
    required this.expiresAt,
    required this.region,
    this.isActive = true,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

class AffiliateManager {
  static final AffiliateManager _instance = AffiliateManager._internal();
  factory AffiliateManager() => _instance;
  AffiliateManager._internal();

  final List<AffiliateOffer> _offers = [];
  int _currentIndex = 0;
  final Random _rng = Random();

  Future<void> loadOffers() async {
    // Seed demo offers; production would load from affiliate API feed
    final now = DateTime.now();
    _offers.addAll([
      AffiliateOffer(
        id: 'a1',
        title: 'Classic Board Game Set',
        description: 'Family game night essential — 25% off today',
        imageUrl: '',
        affiliateUrl: 'https://www.amazon.in/s?k=board+games',
        category: 'board_games',
        expiresAt: now.add(const Duration(days: 30)),
        region: 'IN',
      ),
      AffiliateOffer(
        id: 'a2',
        title: 'Bluetooth Party Speaker',
        description: 'Waterproof, 12-hour battery',
        imageUrl: '',
        affiliateUrl: 'https://www.amazon.in/s?k=bluetooth+speaker',
        category: 'gaming_accessories',
        expiresAt: now.add(const Duration(days: 14)),
        region: 'IN',
      ),
      AffiliateOffer(
        id: 'a3',
        title: 'Party Pack Bundle',
        description: 'Everything you need for game night',
        imageUrl: '',
        affiliateUrl: 'https://www.amazon.in/s?k=party+accessories',
        category: 'party_accessories',
        expiresAt: now.add(const Duration(days: 7)),
        region: 'IN',
      ),
      AffiliateOffer(
        id: 'a4',
        title: 'Wireless Earbuds',
        description: 'Perfect for online game sessions',
        imageUrl: '',
        affiliateUrl: 'https://www.amazon.in/s?k=wireless+earbuds',
        category: 'gaming_accessories',
        expiresAt: now.add(const Duration(days: 21)),
        region: 'IN',
      ),
    ]);
    _cleanExpired();
  }

  AffiliateOffer? getCurrentOffer({String? region, String? category}) {
    final candidates = _offers.where((o) {
      if (!o.isActive || o.isExpired) return false;
      if (region != null && o.region != region && o.region != 'ALL') return false;
      if (category != null && o.category != category && category != 'all') return false;
      return true;
    }).toList();
    if (candidates.isEmpty) return null;
    if (_currentIndex >= candidates.length) _currentIndex = 0;
    final offer = candidates[_currentIndex];
    _currentIndex = (_currentIndex + 1) % candidates.length;
    return offer;
  }

  void disableOffer(String id) {
    final offer = _offers.firstWhere(
      (o) => o.id == id,
      orElse: () => AffiliateOffer(id: '', title: '', description: '', imageUrl: '', affiliateUrl: '', category: '', expiresAt: DateTime.now(), region: ''),
    );
    if (offer.id.isNotEmpty) offer.isActive = false;
  }

  void _cleanExpired() {
    for (final o in _offers) {
      if (o.isExpired) o.isActive = false;
    }
  }

  Widget buildOfferCard({VoidCallback? onTap}) {
    final offer = getCurrentOffer();
    if (offer == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🎁 ${offer.title}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(offer.description, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: SnakeBiteTheme.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
              child: const Text('Affiliate — We may earn a commission', style: TextStyle(fontSize: 10, color: SnakeBiteTheme.accent)),
            ),
          ],
        ),
      ),
    );
  }
}
