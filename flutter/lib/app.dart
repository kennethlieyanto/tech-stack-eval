import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'state/cart_controller.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/food_screen.dart';
import 'screens/home_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/order_detail_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/restaurant_screen.dart';
import 'widgets/mobile_frame.dart';

class FoodHubApp extends StatefulWidget {
  const FoodHubApp({super.key});

  @override
  State<FoodHubApp> createState() => _FoodHubAppState();
}

class _FoodHubAppState extends State<FoodHubApp> {
  late final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => FoodHubShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/food',
            builder: (context, state) => const FoodScreen(),
          ),
          GoRoute(
            path: '/restaurant/:id',
            builder: (context, state) => RestaurantScreen(
              restaurantId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
            ),
          ),
          GoRoute(
            path: '/cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: '/checkout',
            builder: (context, state) => const CheckoutScreen(),
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrdersScreen(),
          ),
          GoRoute(
            path: '/orders/:id',
            builder: (context, state) => OrderDetailScreen(
              orderId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
            ),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => FoodHubShell(
      location: state.uri.path,
      child: const NotFoundScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FoodHub',
      debugShowCheckedModeBanner: false,
      theme: buildFoodHubTheme(),
      routerConfig: _router,
      builder: (context, child) => MobileFrame(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

class FoodHubShell extends StatelessWidget {
  const FoodHubShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isHome = location == '/' ||
        location == '/food' ||
        location.startsWith('/restaurant');
    final isOrders = location.startsWith('/orders');
    final isCart = location == '/cart' || location == '/checkout';
    final isProfile = location == '/profile';

    return Scaffold(
      backgroundColor: FoodHubColors.cream,
      body: SafeArea(bottom: false, child: child),
      bottomNavigationBar: FoodHubBottomNav(
        home: isHome,
        orders: isOrders,
        cart: isCart,
        profile: isProfile,
      ),
    );
  }
}

class FoodHubBottomNav extends StatelessWidget {
  const FoodHubBottomNav({
    super.key,
    required this.home,
    required this.orders,
    required this.cart,
    required this.profile,
  });

  final bool home;
  final bool orders;
  final bool cart;
  final bool profile;

  @override
  Widget build(BuildContext context) {
    final totalItems = context.watch<CartController>().totalItems;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: FoodHubColors.surface,
        border: Border(top: BorderSide(color: FoodHubColors.line)),
      ),
      padding: EdgeInsets.fromLTRB(8, 7, 8, 7 + bottomInset),
      child: Row(
        children: [
          _NavItem(
            icon: Icons.home_rounded,
            label: 'Home',
            active: home,
            onTap: () => context.go('/'),
          ),
          _NavItem(
            icon: Icons.receipt_long_rounded,
            label: 'Orders',
            active: orders,
            onTap: () => context.go('/orders'),
          ),
          _NavItem(
            icon: Icons.shopping_bag_rounded,
            label: 'Cart',
            active: cart,
            badge: totalItems,
            onTap: () => context.go('/cart'),
          ),
          _NavItem(
            icon: Icons.person_rounded,
            label: 'Profile',
            active: profile,
            onTap: () => context.go('/profile'),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final color = active ? FoodHubColors.coral : FoodHubColors.faint;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: active ? FoodHubColors.coralSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, size: 23, color: color),
                  if (badge > 0)
                    Positioned(
                      right: -8,
                      top: -5,
                      child: Container(
                        constraints:
                            const BoxConstraints(minWidth: 16, minHeight: 16),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: const BoxDecoration(
                          color: FoodHubColors.coral,
                          borderRadius: BorderRadius.all(Radius.circular(999)),
                        ),
                        child: Text(
                          badge > 9 ? '9+' : '$badge',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
