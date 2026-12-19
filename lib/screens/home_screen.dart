import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/meal_provider.dart';
import '../services/meal_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import '../widgets/theme_toggle.dart';
import 'favorites_screen.dart';
import 'meal_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _random() async {
    try {
      final meal = await MealService().random();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MealDetailScreen(meal: meal)),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _confirmSignOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) context.read<AuthProvider>().signOut();
  }

  Widget _body(MealProvider p) {
    switch (p.status) {
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadStatus.error:
        return ErrorView(message: p.error, onRetry: p.retry);
      case LoadStatus.empty:
        return const EmptyView(message: 'No meals found. Try another search.');
      case LoadStatus.success:
        return LayoutBuilder(
          builder: (context, box) {
            final cols = (box.maxWidth / 200).floor().clamp(2, 6).toInt();
            return GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                childAspectRatio: 0.85,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: p.meals.length,
              itemBuilder: (_, i) => MealCard(meal: p.meals[i]),
            );
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MealProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Finder'),
        actions: [
          IconButton(
            tooltip: 'Random meal',
            icon: const Icon(Icons.casino),
            onPressed: _random,
          ),
          IconButton(
            tooltip: 'Favorites',
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesScreen()),
            ),
          ),
          const ThemeToggle(),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: _confirmSignOut,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search meals...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (v) {
                if (v.trim().isNotEmpty) p.search(v.trim());
              },
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: p.categories
                  .map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c.name),
                        selected: p.selected == c.name,
                        onSelected: (_) => p.selectCategory(c.name),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(child: _body(p)),
        ],
      ),
    );
  }
}
