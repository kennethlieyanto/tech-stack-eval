import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/restaurant.dart';
import '../state/cart_controller.dart';
import '../widgets/common.dart';
import '../widgets/restaurant_widgets.dart';

class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key, required this.restaurantId});

  final int restaurantId;

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  late final ApiClient _api;
  late Future<RestaurantDetail?> _future;
  String _category = 'All';

  @override
  void initState() {
    super.initState();
    _api = context.read<ApiClient>();
    _load();
  }

  void _load() {
    _future = _api.getRestaurant(widget.restaurantId);
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/food');
    }
  }

  void _add(RestaurantDetail restaurant, MenuItem item) {
    if (!restaurant.isOpen) {
      showFoodHubSnack(context, 'This restaurant is currently closed.');
      return;
    }
    if (!item.isAvailable) {
      showFoodHubSnack(context, '${item.name} is sold out.');
      return;
    }

    final cart = context.read<CartController>();
    if (!cart.belongsTo(restaurant.id)) {
      cart.clear();
      showFoodHubSnack(context, 'Started a new cart at ${restaurant.name}.');
    }
    cart.add(restaurant, item);
    showFoodHubSnack(context, '${item.name} added to cart.');
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();

    return FutureBuilder<RestaurantDetail?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Column(
            children: [
              PageHeader(
                title: 'Restaurant',
                onBack: _back,
              ),
              const LinearProgressIndicator(minHeight: 3),
            ],
          );
        }

        final restaurant = snapshot.data;
        final error = snapshot.hasError
            ? (snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Could not reach the kitchen.')
            : null;

        if (restaurant == null) {
          return Column(
            children: [
              PageHeader(title: 'Restaurant', onBack: _back),
              Expanded(
                child: EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Restaurant unavailable',
                  message: error ?? 'This restaurant could not be found.',
                  actionLabel: 'Try again',
                  onAction: () => setState(_load),
                ),
              ),
            ],
          );
        }

        final categoryValues =
            restaurant.menuItems.map((item) => item.category).toSet().toList()
              ..sort();
        final categories = <String>['All', ...categoryValues];
        final menu = _category == 'All'
            ? restaurant.menuItems
            : restaurant.menuItems
                .where((item) => item.category == _category)
                .toList(growable: false);

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _RestaurantHero(
                    restaurant: restaurant,
                    cartCount: cart.totalItems,
                    onBack: _back,
                    onCart: () => context.go('/cart'),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -24),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: FoodHubCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              restaurant.name,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            if (restaurant.description != null) ...[
                              const SizedBox(height: 5),
                              Text(
                                restaurant.description!,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 9),
                            Wrap(
                              spacing: 6,
                              runSpacing: 5,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SoftPill(
                                  label: rating(restaurant.rating),
                                  icon: Icons.star_rounded,
                                  background: const Color(0xFFFFF5DC),
                                  foreground: const Color(0xFF8A5C00),
                                ),
                                SoftPill(
                                  label: restaurant.cuisine,
                                  background: FoodHubColors.coralSoft,
                                  foreground: FoodHubColors.coralDark,
                                ),
                                Text(
                                  '${restaurant.menuItems.length} menu items',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontSize: 9.5),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 14,
                                  color: FoodHubColors.faint,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    restaurant.address,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(fontSize: 10.5),
                                  ),
                                ),
                              ],
                            ),
                            if (!restaurant.isOpen) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(11),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF5DC),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'This restaurant is currently closed. You can browse the menu, but ordering is paused.',
                                  style: TextStyle(
                                    color: Color(0xFF8A5C00),
                                    fontSize: 10.5,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 54,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
                      children: [
                        for (final category in categories)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(category),
                              selected: _category == category,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _category = category),
                              labelStyle: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _category == category
                                    ? Colors.white
                                    : FoodHubColors.muted,
                              ),
                              selectedColor: FoodHubColors.coral,
                              backgroundColor: FoodHubColors.surface,
                              side: BorderSide(
                                color: _category == category
                                    ? FoodHubColors.coral
                                    : FoodHubColors.line,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
                    child: Column(
                      children: [
                        for (final item in menu)
                          MenuTile(
                            item: item,
                            available: restaurant.isOpen,
                            onAdd: () => _add(restaurant, item),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (cart.hasItems)
              _CartBar(cart: cart, onOpen: () => context.go('/cart')),
          ],
        );
      },
    );
  }
}

class _RestaurantHero extends StatelessWidget {
  const _RestaurantHero({
    required this.restaurant,
    required this.cartCount,
    required this.onBack,
    required this.onCart,
  });

  final RestaurantDetail restaurant;
  final int cartCount;
  final VoidCallback onBack;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: SizedBox(
        height: 232,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FoodHubImage(
              url: restaurant.imageUrl,
              initials: initials(restaurant.name),
              seed: restaurant.id,
              initialsFontSize: 42,
              borderRadius: BorderRadius.zero,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x5C000000),
                    Color(0x05000000),
                    Color(0x94000000),
                  ],
                  stops: [0, 0.38, 1],
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: onBack,
                    background: Colors.white.withValues(alpha: 0.94),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      RoundIconButton(
                        icon: Icons.shopping_bag_rounded,
                        onTap: onCart,
                        background: Colors.white.withValues(alpha: 0.94),
                      ),
                      if (cartCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            decoration: const BoxDecoration(
                              color: FoodHubColors.coral,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(999)),
                            ),
                            child: Text(
                              cartCount > 9 ? '9+' : '$cartCount',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                height: 1.7,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 36,
              child: Row(
                children: [
                  SoftPill(
                    label: restaurant.isOpen ? 'Open now' : 'Closed',
                    background: restaurant.isOpen
                        ? const Color(0xFFE5F7EF)
                        : const Color(0xFFF1EAE5),
                    foreground: restaurant.isOpen
                        ? const Color(0xFF12734F)
                        : const Color(0xFF8C7D74),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${deliveryEstimate(restaurant.id)} · ${distance(restaurant.id)}',
                    style: const TextStyle(
                      color: Color(0xF2FFFFFF),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      shadows: [
                        Shadow(color: Color(0x66000000), blurRadius: 8),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartBar extends StatelessWidget {
  const _CartBar({required this.cart, required this.onOpen});

  final CartController cart;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
      decoration: const BoxDecoration(
        color: FoodHubColors.cream,
        border: Border(top: BorderSide(color: FoodHubColors.line)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onOpen,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${cart.totalItems} item${cart.totalItems == 1 ? '' : 's'} · ${money(cart.subtotal)}',
              ),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('View cart'),
                  SizedBox(width: 5),
                  Icon(Icons.arrow_forward_rounded, size: 17),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
