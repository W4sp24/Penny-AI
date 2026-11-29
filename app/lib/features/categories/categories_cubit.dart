import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/default_categories.dart';
import '../../data/models/category.dart';
import '../../data/repositories/category_repository.dart';

/// Keeps the signed-in user's categories up to date for any screen that
/// shows category chips or icons.
///
/// It starts with the 11 default categories, so chips show right away
/// (and offline), then switches to the live list from Firestore.
///
/// ```dart
/// BlocProvider(
///   create: (context) => CategoriesCubit(context.read<CategoryRepository>()),
///   child: ...,
/// )
/// ```
class CategoriesCubit extends Cubit<List<Category>> {
  CategoriesCubit(this._repository) : super(defaultCategories) {
    try {
      _subscription = _repository.watch().listen(
        (categories) {
          if (categories.isNotEmpty) emit(categories);
        },
        onError: (Object _) {}, // keep showing what we have
      );
    } catch (_) {
      // Signed out: watch() throws. Keep the defaults.
    }
  }

  final CategoryRepository _repository;
  StreamSubscription<List<Category>>? _subscription;

  /// The category with [id], or null if it isn't in the list.
  Category? byId(String? id) {
    for (final c in state) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
