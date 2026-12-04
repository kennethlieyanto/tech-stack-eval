import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final Future<int> _orderCount;

  @override
  void initState() {
    super.initState();
    _orderCount = context
        .read<ApiClient>()
        .getOrders()
        .then((orders) => orders.length)
        .catchError((Object _) => -1);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _ProfileHero(orderCount: _orderCount),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Account', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              FoodHubCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _MenuRow(
                      icon: Icons.location_on_rounded,
                      title: 'Saved addresses',
                      subtitle: 'Home, office and more',
                      onTap: () => _comingSoon('Saved addresses'),
                    ),
                    _MenuRow(
                      icon: Icons.credit_card_rounded,
                      title: 'Payment methods',
                      subtitle: 'Cards, e-wallet and cash',
                      onTap: () => _comingSoon('Payment methods'),
                    ),
                    _MenuRow(
                      icon: Icons.local_offer_rounded,
                      title: 'Vouchers & promos',
                      subtitle: '3 rewards waiting for you',
                      onTap: () => _comingSoon('Vouchers'),
                      last: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Support', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              FoodHubCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _MenuRow(
                      icon: Icons.receipt_long_rounded,
                      title: 'My orders',
                      subtitle: 'Track active and past orders',
                      onTap: () => context.go('/orders'),
                    ),
                    _MenuRow(
                      icon: Icons.support_agent_rounded,
                      title: 'Help center',
                      subtitle: 'FAQs and live chat',
                      onTap: () => _comingSoon('Help center'),
                    ),
                    _MenuRow(
                      icon: Icons.settings_rounded,
                      title: 'Settings',
                      subtitle: 'Notifications, language and privacy',
                      onTap: () => _comingSoon('Settings'),
                      last: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FoodHubCard(
                child: Column(
                  children: [
                    SoftPill(
                      label: 'FoodHub demo',
                      background: FoodHubColors.coralSoft,
                      foreground: FoodHubColors.coralDark,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Flutter client · Server, WASM, Auto, Avalonia and Flutter\n'
                      'v1.0.0 · consumes mobile-eval.suryapamenang.com/api',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.55,
                        color: FoodHubColors.faint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _comingSoon(String feature) {
    showFoodHubSnack(context, '$feature is coming soon.');
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.orderCount});

  final Future<int> orderCount;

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
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -50,
              top: -60,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                    width: 24,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 26),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Center(
                          child: Text(
                            'FH',
                            style: TextStyle(
                              color: FoodHubColors.coral,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 13),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'FoodHub Guest',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'guest@foodhub.demo · Kemang, Jakarta',
                              style: TextStyle(
                                color: Color(0xD9FFFFFF),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _Stat(
                          value: FutureBuilder<int>(
                            future: orderCount,
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) return const Text('—');
                              final count = snapshot.data!;
                              return Text(count < 0 ? '—' : '$count');
                            },
                          ),
                          label: 'Orders',
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(child: _Stat(value: Text('3'), label: 'Favourites')),
                      const SizedBox(width: 8),
                      const Expanded(child: _Stat(value: Text('240'), label: 'Points')),
                    ],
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

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final Widget value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          DefaultTextStyle(
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
            child: value,
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xCFFFFFFF),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.last = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(
                  bottom: BorderSide(color: FoodHubColors.line),
                ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: FoodHubColors.coralSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 19, color: FoodHubColors.coral),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Color(0xFFC9BDB5),
            ),
          ],
        ),
      ),
    );
  }
}
