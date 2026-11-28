import '../models/category.dart';

abstract class CategoryRepository {
  Stream<List<Category>> watchCategories();
  Future<void> add(Category category); // FR-09
  Future<void> rename(String categoryId, String name); // FR-09
  Future<void> delete(String categoryId); // FR-09
}
