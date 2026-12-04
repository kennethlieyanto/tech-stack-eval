import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../state/cart_controller.dart';
import '../widgets/common.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/food');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();

    return ListView(
      padding: const EdgeInsets.only(bottom: 26),
      children: [
        PageHeader(
          title: 'Your cart',
          subtitle: cart.isEmpty ? 'Nothing here yet' : cart.restaurantName,
          onBack: () => _back(context),
          action: cart.isEmpty
              ? null
              : RoundIconButton(
                  icon: Icons.delete_outline_rounded,
                  foreground: FoodHubColors.red,
                  onTap: () {
                    cart.clear();
                    showFoodHubSnack(context, 'Cart cleared.');
                  },
                ),
        ),
        if (cart.isEmpty)
          EmptyState(
            icon: Icons.shopping_bag_rounded,
            title: 'Your cart is empty',
            message:
                'Add something delicious from a restaurant and it will show up here.',
            actionLabel: 'Browse restaurants',
            onAction: () => context.push('/food'),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: Column(
              children: [
                for (final line in cart.lines)
                  _CartLineTile(
                    line: line,
                    onIncrement: () => cart.increment(line),
                    onDecrement: () => cart.decrement(line),
                    onRemove: () => cart.remove(line),
                  ),
                const SizedBox(height: 4),
                FoodHubCard(
                  child: Column(
                    children: [
                      _SummaryRow(
                        label:
                            'Subtotal · ${cart.totalItems} item${cart.totalItems == 1 ? '' : 's'}',
                        value: money(cart.subtotal),
                      ),
                      const _SummaryRow(
                        label: 'Service fee',
                        value: 'Free',
                        valueColor: FoodHubColors.green,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(),
                      ),
                      _SummaryRow(
                        label: 'Total',
                        value: money(cart.subtotal),
                        emphasized: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.push('/checkout'),
                    child: Text(
                      'Continue to checkout · ${money(cart.subtotal)}',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.push('/food'),
                    child: const Text('Add more items'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartLine line;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FoodHubCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: FoodHubImage(
                url: line.item.imageUrl,
                initials: initials(line.item.name),
                seed: line.item.id,
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${money(line.item.price)} each',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _QtyButton(
                        icon: Icons.remove_rounded,
                        onTap: onDecrement,
                      ),
                      SizedBox(
                        width: 30,
                        child: Text(
                          '${line.quantity}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _QtyButton(
                        icon: Icons.add_rounded,
                        onTap: onIncrement,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  money(line.lineTotal),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onRemove,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: FoodHubColors.faint,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FoodHubColors.coralSoft,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(
          width: 26,
          height: 26,
          child: Icon(icon, size: 15, color: FoodHubColors.coral),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasized
                  ? const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    )
                  : Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: emphasized ? 16 : 11,
              fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ??
                  (emphasized ? FoodHubColors.coral : FoodHubColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}
