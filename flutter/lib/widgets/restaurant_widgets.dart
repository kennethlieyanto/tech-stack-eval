import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/restaurant.dart';
import 'common.dart';

class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
  });

  final Restaurant restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: FoodHubCard(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                SizedBox(
                  width: 88,
                  height: 88,
                  child: FoodHubImage(
                    url: restaurant.imageUrl,
                    initials: initials(restaurant.name),
                    seed: restaurant.id,
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${restaurant.cuisine} · ${deliveryEstimate(restaurant.id)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 5,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SoftPill(
                            label: restaurant.isOpen ? 'Open' : 'Closed',
                            background: restaurant.isOpen
                                ? const Color(0xFFE5F7EF)
                                : const Color(0xFFF1EAE5),
                            foreground: restaurant.isOpen
                                ? const Color(0xFF12734F)
                                : const Color(0xFF8C7D74),
                          ),
                          SoftPill(
                            label: rating(restaurant.rating),
                            icon: Icons.star_rounded,
                            background: const Color(0xFFFFF5DC),
                            foreground: const Color(0xFF8A5C00),
                          ),
                          Text(
                            distance(restaurant.id),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 9.5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final String status;

  static (Color, Color) colors(String status) => switch (status) {
        'Pending' => (const Color(0xFFFFF5DC), const Color(0xFF8A5C00)),
        'Preparing' => (const Color(0xFFE8F0FF), const Color(0xFF2858B8)),
        'Ready' => (const Color(0xFFE5F7EF), const Color(0xFF12734F)),
        'Completed' => (const Color(0xFFF1EAE5), const Color(0xFF6B6560)),
        'Cancelled' => (const Color(0xFFFFE7E7), const Color(0xFFA52A2A)),
        _ => (const Color(0xFFF1EAE5), const Color(0xFF6B6560)),
      };

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = colors(status);
    return SoftPill(
      label: statusLabel(status),
      background: background,
      foreground: foreground,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    );
  }
}

class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.item,
    required this.available,
    required this.onAdd,
  });

  final MenuItem item;
  final bool available;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final canAdd = available && item.isAvailable;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onAdd,
          child: FoodHubCard(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                SizedBox(
                  width: 82,
                  height: 82,
                  child: FoodHubImage(
                    url: item.imageUrl,
                    initials: initials(item.name),
                    seed: item.id,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (item.description != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          item.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                      const SizedBox(height: 7),
                      Text(
                        money(item.price),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: FoodHubColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (canAdd)
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: FoodHubColors.coralSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: FoodHubColors.coral,
                      size: 20,
                    ),
                  )
                else
                  SizedBox(
                    width: 46,
                    child: Text(
                      item.isAvailable ? 'Closed' : 'Sold out',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: FoodHubColors.red,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
