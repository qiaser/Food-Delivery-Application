import 'package:get/get.dart';
import '../data/models/product_model.dart';
import '../data/repositories/mock_data_repository.dart';

class HomeController extends GetxController {
  final RxInt currentNavIndex = 0.obs;
  final RxBool isLoading = false.obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<ProductModel> _allProducts = <ProductModel>[].obs;
  final RxList<ProductModel> featuredProducts = <ProductModel>[].obs;
  final RxList<ProductModel> popularProducts = <ProductModel>[].obs;
  final RxString selectedCategoryId = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxList<ProductModel> searchResults = <ProductModel>[].obs;
  final RxBool isSearching = false.obs;

  /// Products filtered by selected category (used by "See all" / category view)
  List<ProductModel> get filteredProducts {
    if (selectedCategoryId.value == 'all') return _allProducts;
    return _allProducts
        .where((p) => p.categoryId == selectedCategoryId.value)
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadData();
    // Re-filter popular list whenever category changes
    ever(selectedCategoryId, (_) => _applyFilter());
  }

  Future<void> loadData() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 800));
    categories.value = MockDataRepository.getCategories();
    _allProducts.value = MockDataRepository.getProducts();
    featuredProducts.value = MockDataRepository.getFeaturedProducts();
    popularProducts.value = MockDataRepository.getPopularProducts();
    isLoading.value = false;
  }

  void _applyFilter() {
    final id = selectedCategoryId.value;
    if (id == 'all') {
      popularProducts.value = MockDataRepository.getPopularProducts();
      featuredProducts.value = MockDataRepository.getFeaturedProducts();
    } else {
      final byCategory = MockDataRepository.getProductsByCategory(id);
      popularProducts.value = byCategory;
      featuredProducts.value = byCategory.where((p) => p.isFeatured).toList();
    }
  }

  void changeNavIndex(int index) {
    currentNavIndex.value = index;
  }

  void selectCategory(String categoryId) {
    selectedCategoryId.value = categoryId;
  }

  void onSearch(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      searchResults.clear();
      isSearching.value = false;
      return;
    }
    isSearching.value = true;
    searchResults.value = MockDataRepository.searchProducts(query);
  }

  void clearSearch() {
    searchQuery.value = '';
    searchResults.clear();
    isSearching.value = false;
  }

  List<ProductModel> getProductsByCategory(String categoryId) {
    if (categoryId == 'all') return MockDataRepository.getProducts();
    return MockDataRepository.getProductsByCategory(categoryId);
  }
}
