import 'package:flutter/material.dart';
import '../../models/store_item.dart';
import '../../services/iap_service.dart';
import '../../services/progress_repository.dart';

class ArmoryScreen extends StatelessWidget {
  const ArmoryScreen({
    super.key,
    required this.repository,
    required this.iapService,
  });

  final ProgressRepository repository;
  final IapService iapService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0F17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141824),
        foregroundColor: Colors.white,
        title: const Text(
          'Armory & Future Store',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListenableBuilder(
        listenable: repository,
        builder: (context, _) {
          final progress = repository.progress;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B2B24),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF26A69A)),
                  ),
                  child: const Text(
                    'FREE-FOR-ALL GUARANTEE: All 50 levels, story chapters, and tier promotions are 100% free. Optional cosmetic In-App Purchases will arrive in a future update.',
                    style: TextStyle(color: Colors.white, fontSize: 12.5),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.3,
                    ),
                    itemCount: StoreItem.catalog.length,
                    itemBuilder: (context, index) {
                      final item = StoreItem.catalog[index];
                      final unlocked =
                          progress.unlockedItemIds.contains(item.id);
                      final equipped = progress.equippedAuraId == item.id;

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161B28),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: equipped
                                ? item.previewColor
                                : Colors.white12,
                            width: equipped ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: item.previewColor.withValues(alpha: 0.25),
                                border: Border.all(color: item.previewColor),
                              ),
                              child: Icon(
                                item.isFreeForAll
                                    ? Icons.auto_awesome
                                    : Icons.shopping_bag_outlined,
                                color: item.previewColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white60,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (item.isFreeForAll)
                              ElevatedButton(
                                onPressed: unlocked
                                    ? () => repository.equipAura(item.id)
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: equipped
                                      ? item.previewColor
                                      : Colors.white12,
                                  foregroundColor:
                                      equipped ? Colors.black : Colors.white,
                                ),
                                child: Text(
                                  equipped
                                      ? 'EQUIPPED'
                                      : (unlocked ? 'EQUIP' : 'LOCKED'),
                                  style: const TextStyle(fontSize: 11),
                                ),
                              )
                            else
                              OutlinedButton(
                                onPressed: () async {
                                  final res =
                                      await iapService.purchaseItem(item);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(res.message)),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFFFD54F),
                                  side: const BorderSide(
                                    color: Color(0xFFFFD54F),
                                  ),
                                ),
                                child: Text(
                                  item.futurePriceLabel ?? 'Soon',
                                  style: const TextStyle(fontSize: 10.5),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
