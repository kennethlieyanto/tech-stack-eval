import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/order.dart';
import '../widgets/common.dart';
import '../widgets/restaurant_widgets.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late final ApiClient _api;
  late Future<Order?> _future;

  @override
  void initState() {
    super.initState();
    _api = context.read<ApiClient>();
    _load();
  }

  void _load() {
    _future = _api.getOrder(widget.orderId);
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/orders');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Order?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Column(
            children: [
              PageHeader(
                title: 'Order #${widget.orderId}',
                onBack: _back,
              ),
              const LinearProgressIndicator(minHeight: 3),
            ],
          );
        }

        final order = snapshot.data;
        final error = snapshot.hasError
            ? (snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Could not reach the kitchen.')
            : null;

        if (order == null) {
          return Column(
            children: [
              PageHeader(
                title: 'Order #${widget.orderId}',
                onBack: _back,
              ),
              Expanded(
                child: EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Order unavailable',
                  message: error ?? 'This order could not be found.',
                  actionLabel: 'Try again',
                  onAction: () => setState(_load),
                ),
              ),
            ],
          );
        }

        final cancelled = order.status == 'Cancelled';
        final statusIndex = switch (order.status) {
          'Pending' => 0,
          'Preparing' => 1,
          'Ready' => 2,
          'Completed' => 3,
          _ => -1,
        };
        const steps = [
          ('Order placed', 'The restaurant has your order.'),
          ('Being prepared', 'Fresh ingredients, hot pans.'),
          ('Ready to serve', 'Your food is ready.'),
          ('Completed', 'Enjoy your meal.'),
        ];

        return ListView(
          padding: const EdgeInsets.only(bottom: 30),
          children: [
            PageHeader(
              title: 'Order #${order.id}',
              subtitle: order.restaurantName,
              onBack: _back,
              action: RoundIconButton(
                icon: Icons.refresh_rounded,
                onTap: () => setState(_load),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
              child: Column(
                children: [
                  FoodHubCard(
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
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    orderDate(order.createdAt),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(status: order.status),
                          ],
                        ),
                        if (cancelled) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE7E7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'This order was cancelled.',
                              style: TextStyle(
                                color: Color(0xFFA52A2A),
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: 12),
                          for (var index = 0; index < steps.length; index++)
                            _TimelineStep(
                              label: steps[index].$1,
                              hint: steps[index].$2,
                              done: index <= statusIndex,
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  FoodHubCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Items',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        for (final item in order.items)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.quantity} × ${item.itemName}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                                Text(
                                  money(item.lineTotal),
                                  style:
                                      Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(),
                        ),
                        Row(
                          children: [
                            Text(
                              '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const Spacer(),
                            Text(
                              money(order.total),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: FoodHubColors.coral,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  FoodHubCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Details',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        _DetailRow(
                          label: 'Customer',
                          value: order.customerName,
                        ),
                        _DetailRow(
                          label: 'Table',
                          value: order.tableNumber?.toString() ?? 'Takeaway',
                        ),
                        if (order.notes != null && order.notes!.isNotEmpty)
                          _DetailRow(
                            label: 'Notes',
                            value: order.notes!,
                            alignEnd: true,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => context.go('/food'),
                      child: const Text('Order something else'),
                    ),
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

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.label,
    required this.hint,
    required this.done,
  });

  final String label;
  final String hint;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? FoodHubColors.green : FoodHubColors.line,
            ),
            child: done
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                : null,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 1),
                Text(hint, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: alignEnd ? TextAlign.right : TextAlign.left,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: FoodHubColors.ink,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
