import 'package:flutter/material.dart';

import '../services/favorites_service.dart';
import '../widgets/state_views.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _favs = FavoritesService();
  late Stream<FavoritesData> _stream;

  @override
  void initState() {
    super.initState();
    _stream = _favs.favorites();
  }

  void _retry() => setState(() => _stream = _favs.favorites());

  @override
  Widget build(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('My Favorites')),
      body: StreamBuilder<FavoritesData>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return ErrorView(
              message: 'Could not load favorites\n${snap.error}',
              onRetry: _retry,
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final meals = snap.data!.meals;
          final pending = snap.data!.pending;
          if (meals.isEmpty) {
            return const EmptyView(
              message: 'No favorites yet. Tap the heart on a meal!',
            );
          }
          return Column(
            children: [
              if (pending)
                Container(
                  width: double.infinity,
                  color: scheme.secondaryContainer,
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.cloud_sync,
                          size: 18, color: scheme.onSecondaryContainer),
                      const SizedBox(width: 8),
                      Text(
                        'Syncing changes...',
                        style: TextStyle(color: scheme.onSecondaryContainer),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  itemCount: meals.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final m = meals[i];
                    return Dismissible(
                      key: ValueKey(m.id),
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => _favs.remove(
                        m.id,
                        onError: (e) => messenger.showSnackBar(
                          SnackBar(content: Text('Could not sync: $e')),
                        ),
                      ),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            m.thumb,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox(
                              width: 56,
                              height: 56,
                              child: Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                        title: Text(m.name),
                        subtitle: Text(m.category ?? ''),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MealDetailScreen(meal: m),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
