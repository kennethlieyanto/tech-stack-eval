import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';

class MobileFrame extends StatelessWidget {
  const MobileFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return child;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 520 && constraints.maxHeight >= 640;
        if (!isDesktop) {
          return child;
        }

        final height = math.min(924.0, constraints.maxHeight - 36);

        return ColoredBox(
          color: FoodHubColors.pageBackground,
          child: Center(
            child: SizedBox(
              width: 430,
              height: height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x38000000),
                      blurRadius: 60,
                      offset: Offset(0, 24),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(34),
                  child: Material(
                    color: FoodHubColors.cream,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
