import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/theme.dart';
import '../models/restaurant.dart';
import '../widgets/common.dart';
import '../widgets/restaurant_widgets.dart';

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  late final ApiClient _api;
  late Future<List<Restaurant>> _future;
  final _searchController = TextEditingController();
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _api = context.read<ApiClient>();
    _load();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _load() {
    _future = _api.getRestaurants();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  List<Restaurant> _filtered(List<Restaurant> restaurants) {
    var items = restaurants;
    final term = _searchController.text.trim().toLowerCase();
    if (term.isNotEmpty) {
      items = items.where((restaurant) {
        return restaurant.name.toLowerCase().contains(term) ||
            restaurant.cuisine.toLowerCase().contains(term) ||
            (restaurant.description?.toLowerCase().contains(term) ?? false);
      }).toList(growable: false);
    }

    return switch (_filter) {
      'Open now' => items.where((item) => item.isOpen).toList(growable: false),
      'Top rated' => items
          .where((item) => item.rating >= 4.7)
          .toList(growable: false)
        ..sort((a, b) => b.rating.compareTo(a.rating)),
      _ => items,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Restaurant>>(
      future: _future,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState == ConnectionState.waiting;
        final error = snapshot.hasError
            ? (snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Could not reach the kitchen. Check that Demo.Api is running.')
            : null;
        final filtered = _filtered(snapshot.data ?? const <Restaurant>[]);

        return ListView(
          padding: const EdgeInsets.only(bottom: 26),
          children: [
            PageHeader(
              title: 'Food',
              subtitle: 'Restaurants near Kemang',
              onBack: _back,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search restaurants or cuisine',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: FoodHubColors.faint,
                    size: 20,
                  ),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () => _searchController.clear(),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: FoodHubColors.faint,
                          ),
                        ),
                ),
              ),
            ),
            SizedBox(
              height: 58,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                children: [
                  for (final filter in const ['All', 'Open now', 'Top rated'])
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
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    switch (_filter) {
                      'Open now' => 'Open right now',
                      'Top rated' => 'Top rated near you',
                      _ => 'All restaurants',
                    },
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${filtered.length} restaurant${filtered.length == 1 ? '' : 's'}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (loading)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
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
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: FoodHubCard(
                  child: EmptyState(
                    icon: Icons.wifi_off_rounded,
                    title: 'Could not load restaurants',
                    message: error,
                    actionLabel: 'Try again',
                    onAction: () => setState(_load),
                  ),
                ),
              )
            else if (filtered.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matches found',
                message: 'Try another cuisine or clear the filters.',
                actionLabel: 'Reset filters',
                onAction: () {
                  _searchController.clear();
                  setState(() => _filter = 'All');
                },
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    for (final restaurant in filtered)
                      RestaurantCard(
                        restaurant: restaurant,
                        onTap: () => context.push(
                          '/restaurant/${restaurant.id}',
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

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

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
