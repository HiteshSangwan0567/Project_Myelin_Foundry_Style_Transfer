# Shadow Chronicles: 50 Trials

A cross-platform **Android & iOS** 2D silhouette martial-arts fighting game built with **Flutter** and the **Flame** 2D game engine.

## Features
- **50-Level Storyline (Boy → Old Master)**:
  - **Act I (Levels 1–10)**: *The Young Boy* (Age 11–14) — Wooden Bo Staff
  - **Act II (Levels 11–20)**: *The Restless Youth* (Age 17–21) — Twin Mist Daggers
  - **Act III (Levels 21–30)**: *The Prime Warrior* (Age 28–36) — Obsidian Katana
  - **Act IV (Levels 31–40)**: *The Scarred Veteran* (Age 46–55) — Heavy Odachi
  - **Act V (Levels 41–50)**: *The Old Master* (Age 68–75) — Ancestral Chi Cane
- **Custom 2D Flame Combat Engine**:
  - Articulated 2D silhouette fighters that physically age across acts (height, build, headband, cloak, beard, and weapon).
  - Light Strike, Heavy Attack, Guard/Block, Jump, Dash, and Chi-powered **Shadow Surge**.
  - Reactive AI scaled per level with boss encounters every 5 levels.
- **Level Scoring & 3-Star Ratings**:
  - Scored on remaining HP, clear speed, combo count, and boss bonuses, persisted locally via `shared_preferences`.
- **Player Tier Promotion**:
  - 7 martial-arts tiers (*Dojo Initiate* → *Eternal Legend*) unlocking permanent HP, Attack, Score multipliers, and free aura cosmetics.
- **Free-For-All + Future IAP Ready**:
  - All 50 levels and progression are 100% free. Includes an abstract `IapService` (`lib/services/iap_service.dart`) and Armory storefront ready for future optional cosmetic In-App Purchases.

## Run & Test
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
