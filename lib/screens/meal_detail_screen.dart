import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../services/meal_service.dart';
import '../widgets/state_views.dart';

class MealDetailScreen extends StatefulWidget {
  final Meal meal;
  const MealDetailScreen({super.key, required this.meal});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final _service = MealService();
  final _favs = FavoritesService();
  late Future<Meal> _future;
  Meal? _full; // meal with full details (what we save to favorites)

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  // If the details are already stored (opened from favorites) no internet is
  // needed. Otherwise fetch them from the API.
  Future<Meal> _load() async {
    if (widget.meal.hasDetails) {
      _full = widget.meal;
      return widget.meal;
    }
    final m = await _service.lookup(widget.meal.id);
    _full = m;
    return m;
  }

  void _retry() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meal.name),
        actions: [
          StreamBuilder<bool>(
            stream: _favs.isFavorite(widget.meal.id),
            builder: (context, snap) {
              final fav = snap.data ?? false;
              return IconButton(
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    fav ? Icons.favorite : Icons.favorite_border,
                    key: ValueKey(fav),
                    color: fav ? Colors.red : null,
                  ),
                ),
                onPressed: () {
                  final messenger = ScaffoldMessenger.of(context);
                  void onError(Object e) => messenger.showSnackBar(
                    SnackBar(content: Text('Could not sync favorite: $e')),
                  );
                  fav
                      ? _favs.remove(widget.meal.id, onError: onError)
                      : _favs.add(_full ?? widget.meal, onError: onError);
                },
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<Meal>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            final e = snap.error;
            return ErrorView(
              message: e is ApiException ? e.message : 'Something went wrong',
              onRetry: _retry,
            );
          }
          final m = snap.data!;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Hero(
                      tag: 'meal-${m.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          m.thumb,
                          width: double.infinity,
                          height: 250,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox(
                            height: 250,
                            child: Center(
                              child: Icon(Icons.broken_image, size: 64),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${m.category ?? ''} • ${m.area ?? ''}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Ingredients',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    ...m.ingredients.map((i) => Text('• $i')),
                    const SizedBox(height: 16),
                    Text(
                      'Instructions',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(m.instructions ?? ''),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
