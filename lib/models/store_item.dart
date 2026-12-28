import 'package:flutter/material.dart';

enum StoreItemType {
  aura,
  weaponSkin,
  supporterPack,
}

class StoreItem {
  const StoreItem({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.previewColor,
    required this.isFreeForAll,
    required this.requiredTierIndex,
    this.futureIapProductId,
    this.futurePriceLabel,
  });

  final String id;
  final String name;
  final String description;
  final StoreItemType type;
  final Color previewColor;
  final bool isFreeForAll;
  final int requiredTierIndex;
  final String? futureIapProductId;
  final String? futurePriceLabel;

  static const List<StoreItem> catalog = [
    StoreItem(
      id: 'aura_default',
      name: 'Pure Shadow',
      description: 'Classic ink-black silhouette aura. Unlocked for all fighters.',
      type: StoreItemType.aura,
      previewColor: Color(0xFF4FC3F7),
      isFreeForAll: true,
      requiredTierIndex: 0,
    ),
    StoreItem(
      id: 'aura_emerald_mist',
      name: 'Emerald Mist Aura',
      description: 'Free tier reward! Earned at Mist Disciple (Tier 3).',
      type: StoreItemType.aura,
      previewColor: Color(0xFF26A69A),
      isFreeForAll: true,
      requiredTierIndex: 2,
    ),
    StoreItem(
      id: 'aura_crimson_fury',
      name: 'Crimson Fury Aura',
      description: 'Free tier reward! Earned at Crimson Master (Tier 5).',
      type: StoreItemType.aura,
      previewColor: Color(0xFFEF5350),
      isFreeForAll: true,
      requiredTierIndex: 4,
    ),
    StoreItem(
      id: 'aura_eternal_gold',
      name: 'Eternal Gold Chi',
      description: 'Free tier reward! Earned at Eternal Legend (Tier 7).',
      type: StoreItemType.aura,
      previewColor: Color(0xFFFFD54F),
      isFreeForAll: true,
      requiredTierIndex: 6,
    ),
    StoreItem(
      id: 'iap_celestial_dragon',
      name: 'Celestial Dragon Pack',
      description: 'Cosmetic dragon chi trail & golden blade skin. Game remains 100% free-to-beat.',
      type: StoreItemType.supporterPack,
      previewColor: Color(0xFFFFB300),
      isFreeForAll: false,
      requiredTierIndex: 0,
      futureIapProductId: 'shadow_chronicles_celestial_pack',
      futurePriceLabel: '\$2.99 (Coming Soon)',
    ),
    StoreItem(
      id: 'iap_void_ronin',
      name: 'Void Ronin Cosmetic',
      description: 'Violet void slash effects & ceremonial cloak. Optional future IAP.',
      type: StoreItemType.weaponSkin,
      previewColor: Color(0xFF9C27B0),
      isFreeForAll: false,
      requiredTierIndex: 0,
      futureIapProductId: 'shadow_chronicles_void_ronin',
      futurePriceLabel: '\$1.99 (Coming Soon)',
    ),
  ];
}
