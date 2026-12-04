import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/restaurant.dart';
import '../widgets/common.dart';
import '../widgets/restaurant_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ApiClient _api;
  late Future<List<Restaurant>> _future;

  @override
  void initState() {
    super.initState();
    _api = context.read<ApiClient>();
    _load();
  }

  void _load() {
    _future = _api.getRestaurants();
  }

  Future<void> _refresh() async {
    setState(_load);
    await _future;
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Good morning';
    if (hour < 15) return 'Good afternoon';
    if (hour < 19) return 'Good evening';
    return 'Good night';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Restaurant>>(
      future: _future,
      builder: (context, snapshot) {
        final restaurants = snapshot.data ?? const <Restaurant>[];
        final loading = snapshot.connectionState == ConnectionState.waiting;
        final error = snapshot.hasError
            ? (snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Could not reach the kitchen. Check that Demo.Api is running.')
            : null;

        return RefreshIndicator(
          color: FoodHubColors.coral,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              _Hero(
                greeting: _greeting,
                onSearch: () => context.push('/food'),
                onAvatar: () => showFoodHubSnack(
                  context,
                  'You are all caught up. No new notifications.',
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ServiceGrid(
                      onService: (service) {
                        if (service.active) {
                          context.push('/food');
                        } else {
                          showFoodHubSnack(
                            context,
                            '${service.name} is coming soon to FoodHub.',
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    const _PromoCard(),
                    if (loading) ...[
                      const SectionHeader(
                        title: 'Popular near you',
                        subtitle: 'Handpicked by FoodHub',
                      ),
                      const _LoadingRow(),
                      const SectionHeader(title: 'All restaurants'),
                      const _SkeletonCard(),
                      const _SkeletonCard(),
                    ] else if (error != null) ...[
                      const SizedBox(height: 22),
                      FoodHubCard(
                        child: EmptyState(
                          icon: Icons.wifi_off_rounded,
                          title: 'Could not reach the kitchen',
                          message: error,
                          actionLabel: 'Try again',
                          onAction: () => setState(_load),
                        ),
                      ),
                    ] else ...[
                      SectionHeader(
                        title: 'Popular near you',
                        subtitle: 'Handpicked by FoodHub',
                        actionLabel: 'See all',
                        onAction: () => context.push('/food'),
                      ),
                      SizedBox(
                        height: 188,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: restaurants.take(4).length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final restaurant = restaurants[index];
                            return _PopularCard(
                              restaurant: restaurant,
                              onTap: () => context.push(
                                '/restaurant/${restaurant.id}',
                              ),
                            );
                          },
                        ),
                      ),
                      SectionHeader(
                        title: 'All restaurants',
                        subtitle:
                            '${restaurants.length} places ready to serve you',
                      ),
                      for (final restaurant in restaurants)
                        RestaurantCard(
                          restaurant: restaurant,
                          onTap: () => context.push(
                            '/restaurant/${restaurant.id}',
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.greeting,
    required this.onSearch,
    required this.onAvatar,
  });

  final String greeting;
  final VoidCallback onSearch;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFD93F27), Color(0xFFE5482F), Color(0xFFF4773D)],
            stops: [0, 0.52, 1],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -60,
              top: -80,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                    width: 26,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DELIVER TO',
                              style: TextStyle(
                                color: Color(0xCCFFFFFF),
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  'Home · Kemang',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Colors.white,
                                  size: 17,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: onAvatar,
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Center(
                              child: Text(
                                'FH',
                                style: TextStyle(
                                  color: FoodHubColors.coral,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    greeting,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'What are you craving today?',
                    style: TextStyle(
                      color: Color(0xD9FFFFFF),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    elevation: 8,
                    shadowColor: const Color(0x29000000),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onSearch,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              color: FoodHubColors.coral,
                              size: 19,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Search restaurants, dishes, cuisines...',
                              style: TextStyle(
                                color: FoodHubColors.faint,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _ServiceItem {
  const _ServiceItem({
    required this.name,
    required this.icon,
    required this.color,
    required this.active,
    required this.soon,
  });

  final String name;
  final IconData icon;
  final Color color;
  final bool active;
  final bool soon;
}

class _ServiceGrid extends StatelessWidget {
  const _ServiceGrid({required this.onService});

  final ValueChanged<_ServiceItem> onService;

  static const _services = [
    _ServiceItem(
      name: 'Food',
      icon: Icons.restaurant_rounded,
      color: FoodHubColors.coral,
      active: true,
      soon: false,
    ),
    _ServiceItem(
      name: 'Ride',
      icon: Icons.two_wheeler_rounded,
      color: Color(0xFF1D9A6C),
      active: false,
      soon: true,
    ),
    _ServiceItem(
      name: 'Car',
      icon: Icons.directions_car_rounded,
      color: Color(0xFF3578E5),
      active: false,
      soon: true,
    ),
    _ServiceItem(
      name: 'Send',
      icon: Icons.local_shipping_rounded,
      color: Color(0xFF8A5C00),
      active: false,
      soon: true,
    ),
    _ServiceItem(
      name: 'Groceries',
      icon: Icons.shopping_basket_rounded,
      color: Color(0xFF7A4FD0),
      active: false,
      soon: true,
    ),
    _ServiceItem(
      name: 'Pharmacy',
      icon: Icons.local_pharmacy_rounded,
      color: FoodHubColors.red,
      active: false,
      soon: true,
    ),
    _ServiceItem(
      name: 'Spa',
      icon: Icons.spa_rounded,
      color: Color(0xFFC04A8E),
      active: false,
      soon: true,
    ),
    _ServiceItem(
      name: 'Bills',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFF3C7A74),
      active: false,
      soon: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: _services.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 6,
        mainAxisSpacing: 12,
        mainAxisExtent: 92,
      ),
      itemBuilder: (context, index) {
        final service = _services[index];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onService(service),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: service.color,
                      borderRadius: BorderRadius.circular(19),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x24000000),
                          blurRadius: 16,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(service.icon, color: Colors.white, size: 27),
                  ),
                  if (service.soon)
                    Positioned(
                      right: -8,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: FoodHubColors.line),
                        ),
                        child: const Text(
                          'Soon',
                          style: TextStyle(
                            color: FoodHubColors.muted,
                            fontSize: 6.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                service.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: FoodHubColors.ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A1912), Color(0xFF4F2417), Color(0xFF7A3220)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -50,
              bottom: -80,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.07),
                    width: 22,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x33FFB020),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          color: Color(0xFFFFD27B),
                          size: 13,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'TODAY ONLY',
                          style: TextStyle(
                            color: Color(0xFFFFD27B),
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '50% off your first\nFoodHub order',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Fresh from the kitchen to your door.\nNo minimum spend, just good food.',
                    style: TextStyle(
                      color: Color(0xB8FFFFFF),
                      fontSize: 11,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.push('/food'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFC7F284),
                      foregroundColor: const Color(0xFF1B2A12),
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Order now',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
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

class _PopularCard extends StatelessWidget {
  const _PopularCard({required this.restaurant, required this.onTap});

  final Restaurant restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 172,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: FoodHubColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: FoodHubColors.line),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x10000000),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 106,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      FoodHubImage(
                        url: restaurant.imageUrl,
                        initials: initials(restaurant.name),
                        seed: restaurant.id,
                        borderRadius: BorderRadius.zero,
                      ),
                      Positioned(
                        top: 9,
                        left: 9,
                        child: SoftPill(
                          label: restaurant.isOpen ? 'Open' : 'Closed',
                          background: restaurant.isOpen
                              ? const Color(0xFFE5F7EF)
                              : const Color(0xFFF1EAE5),
                          foreground: restaurant.isOpen
                              ? const Color(0xFF12734F)
                              : const Color(0xFF8C7D74),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${restaurant.cuisine} · ★ ${rating(restaurant.rating)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Text(
                            '★ ${rating(restaurant.rating)}',
                            style: const TextStyle(
                              color: Color(0xFF8A5C00),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            distance(restaurant.id),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 9),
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

class _LoadingRow extends StatelessWidget {
  const _LoadingRow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 188,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 2,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, _) => Container(
          width: 172,
          decoration: BoxDecoration(
            color: const Color(0xFFF4ECE6),
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4ECE6),
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }
}
