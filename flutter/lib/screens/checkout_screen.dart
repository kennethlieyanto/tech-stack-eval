import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/order.dart';
import '../state/cart_controller.dart';
import '../widgets/common.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'FoodHub Guest');
  final _tableController = TextEditingController();
  final _notesController = TextEditingController();
  bool _placing = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _tableController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/cart');
    }
  }

  Future<void> _placeOrder(CartController cart) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (cart.isEmpty || cart.restaurantId == null) {
      setState(() => _error = 'Your cart is empty.');
      return;
    }

    setState(() {
      _placing = true;
      _error = null;
    });

    try {
      final api = context.read<ApiClient>();
      final table = int.tryParse(_tableController.text.trim());
      final order = await api.createOrder(
        CreateOrderRequest(
          restaurantId: cart.restaurantId!,
          customerName: _nameController.text.trim(),
          tableNumber: table,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
          items: cart.lines
              .map(
                (line) => CreateOrderItem(
                  menuItemId: line.item.id,
                  quantity: line.quantity,
                ),
              )
              .toList(growable: false),
        ),
      );

      cart.clear();
      if (!mounted) return;
      showFoodHubSnack(
        context,
        'Order placed. The kitchen has been notified.',
      );
      context.go('/orders/${order.id}');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ApiException
            ? error.message
            : 'Could not reach the kitchen. Check the API and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _placing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();

    return ListView(
      padding: const EdgeInsets.only(bottom: 26),
      children: [
        PageHeader(
          title: 'Checkout',
          subtitle: cart.restaurantName,
          onBack: _back,
        ),
        if (cart.isEmpty)
          EmptyState(
            icon: Icons.shopping_bag_rounded,
            title: 'Nothing to check out',
            message:
                'Your cart is empty. Pick a restaurant and add a few dishes first.',
            actionLabel: 'Browse restaurants',
            onAction: () => context.push('/food'),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_error != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE7E7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFFA52A2A),
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ),
                  Text(
                    'Order details',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  const _FieldLabel('Your name'),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Who is this order for?',
                    ),
                    validator: (value) => (value == null || value.trim().isEmpty)
                        ? 'Please tell us your name.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  const _FieldLabel('Table number (optional)'),
                  TextFormField(
                    controller: _tableController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(hintText: 'e.g. 4'),
                  ),
                  const SizedBox(height: 12),
                  const _FieldLabel('Special requests'),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      hintText: 'Allergies, no onions, extra spicy...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FoodHubCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Your order',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            SoftPill(
                              label: cart.restaurantName ?? '',
                              background: FoodHubColors.coralSoft,
                              foreground: FoodHubColors.coralDark,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final line in cart.lines)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${line.quantity} × ${line.item.name}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                                Text(
                                  money(line.lineTotal),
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
                            const Expanded(
                              child: Text(
                                'Total',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              money(cart.subtotal),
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
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _placing ? null : () => _placeOrder(cart),
                      child: Text(
                        _placing
                            ? 'Placing your order...'
                            : 'Place order · ${money(cart.subtotal)}',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      'This is a demo checkout. No payment will be taken.',
                      style: TextStyle(
                        fontSize: 10,
                        color: FoodHubColors.faint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: FoodHubColors.ink,
        ),
      ),
    );
  }
}
