import 'dart:async';
import 'package:flutter/material.dart';

/// AdMob banner, interstitial and rewarded ad manager
class AdMobManager {
  static const _testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const _testInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const _testRewardedId = 'ca-app-pub-3940256099942544/5224354917';

  String get bannerAdUnitId => const bool.fromEnvironment('dart.vm.product') ? _prodBannerId : _testBannerId;
  String get interstitialAdUnitId => const bool.fromEnvironment('dart.vm.product') ? _prodInterstitialId : _testInterstitialId;
  String get rewardedAdUnitId => const bool.fromEnvironment('dart.vm.product') ? _prodRewardedId : _testRewardedId;

  static const String _prodBannerId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String _prodInterstitialId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const String _prodRewardedId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';

  bool _initialized = false;
  bool get isInitialized => _initialized;

  /// Initialize AdMob SDK. Must be called before any ad request.
  Future<void> initialize() async {
    // Placeholder for GoogleMobileAds.instance.initialize()
    await Future.delayed(const Duration(milliseconds: 100));
    _initialized = true;
  }

  /// Determine if ads should be shown based on consent and context
  bool canShowAds({bool isChildDirected = false, bool hasConsent = false}) {
    if (isChildDirected) return false;
    return hasConsent;
  }

  /// Show an interstitial ad at natural break points
  Future<bool> showInterstitial({required String placement}) async {
    if (!_initialized) return false;
    // In production: check if ad is loaded, then show
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  /// Show a rewarded ad for cosmetic rewards (board designs, challenge packs)
  Future<bool> showRewarded({required String rewardType}) async {
    if (!_initialized) return false;
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  /// Create a banner widget for eligible screens
  Widget buildBannerWidget({bool isChildDirected = false}) {
    if (isChildDirected) return const SizedBox.shrink();
    return Container(
      height: 50,
      color: Colors.grey[200],
      child: const Center(
        child: Text('Ad Space', style: TextStyle(color: Colors.grey, fontSize: 12)),
      ),
    );
  }
}
