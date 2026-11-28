import '../models/category.dart';

/// Reads the user's categories from users/{uid}/categories.
/// The defaults are written at sign-up (see AuthRepository).
abstract class CategoryRepository {
  /// Live list of the user's categories, sorted by name.
  Stream<List<Category>> watch();
}
