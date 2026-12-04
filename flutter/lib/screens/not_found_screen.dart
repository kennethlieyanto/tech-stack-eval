import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/common.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.explore_off_rounded,
      title: '404 · Off the menu',
      message: 'We could not find that page. It may have moved, or it never existed.',
      actionLabel: 'Back to FoodHub',
      onAction: () => context.go('/'),
    );
  }
}
