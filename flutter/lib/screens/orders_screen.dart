import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/order.dart';
import '../widgets/common.dart';
import '../widgets/restaurant_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final ApiClient _api;
  late Future<List<Order>> _future;
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _api = context.read<ApiClient>();
    _load();
  }

  void _load() {
    _future = _api.getOrders();
  }

  List<Order> _filtered(List<Order> orders) => switch (_filter) {
        'Active' => orders
            .where((order) => const ['Pending', 'Preparing', 'Ready']
                .contains(order.status))
            .toList(growable: false),
        'Past' => orders
            .where((order) => const ['Completed', 'Cancelled']
                .contains(order.status))
            .toList(growable: false),
        _ => orders,
      };

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Order>>(
      future: _future,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState == ConnectionState.waiting;
        final error = snapshot.hasError
            ? (snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Could not reach the kitchen. Check that Demo.Api is running.')
            : null;
        final orders = _filtered(snapshot.data ?? const <Order>[]);

        return ListView(
          padding: const EdgeInsets.only(bottom: 26),
          children: [
            PageHeader(
              title: 'Your orders',
              subtitle: 'Track what is cooking',
              action: RoundIconButton(
                icon: Icons.refresh_rounded,
                onTap: () => setState(_load),
              ),
            ),
            SizedBox(
              height: 58,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                children: [
                  for (final filter in const ['All', 'Active', 'Past'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: _filter == filter,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _filter = filter),
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _filter == filter
                              ? Colors.white
                              : FoodHubColors.muted,
                        ),
                        selectedColor: FoodHubColors.coral,
                        backgroundColor: FoodHubColors.surface,
                        side: BorderSide(
                          color: _filter == filter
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
            if (loading)
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: Column(
                  children: [
                    _LoadingCard(),
                    _LoadingCard(),
                    _LoadingCard(),
                  ],
                ),
              )
            else if (error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: FoodHubCard(
                  child: EmptyState(
                    icon: Icons.wifi_off_rounded,
                    title: 'Could not load orders',
                    message: error,
                    actionLabel: 'Try again',
                    onAction: () => setState(_load),
                  ),
                ),
              )
            else if (orders.isEmpty)
              EmptyState(
                icon: Icons.receipt_long_rounded,
                title: 'No orders yet',
                message: _filter == 'All'
                    ? 'Your FoodHub orders will appear here once you place one.'
                    : 'Nothing in this list right now.',
                actionLabel: 'Find something to eat',
                onAction: () => context.push('/food'),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: Column(
                  children: [
                    for (final order in orders)
                      _OrderCard(
                        order: order,
                        onTap: () => context.push('/orders/${order.id}'),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  String get _summary {
    final items = order.items
        .map((item) => '${item.quantity}× ${item.itemName}')
        .toList(growable: false);
    if (items.isEmpty) {
      return 'No items';
    }
    final visible = items.take(3).join(', ');
    return items.length > 3 ? '$visible +${items.length - 3} more' : visible;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: FoodHubCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.restaurantName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Order #${order.id} · ${relativeTime(order.createdAt)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StatusPill(status: order.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(_summary, style: Theme.of(context).textTheme.bodySmall),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 9),
                  child: Divider(),
                ),
                Row(
                  children: [
                    Text(
                      '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontSize: 10),
                    ),
                    const Spacer(),
                    Text(
                      money(order.total),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 128,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4ECE6),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
