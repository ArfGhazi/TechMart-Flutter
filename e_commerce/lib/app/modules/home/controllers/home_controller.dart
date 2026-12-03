import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/result.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repository/product_repository.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../wishlist/controllers/wishlist_controller.dart';

class HomeController extends GetxController {
  final CartController cartController = Get.find<CartController>();
  final WishlistController wishlistController = Get.find<WishlistController>();
  final ProductRepository _productRepository = Get.find<ProductRepository>();

  final TextEditingController searchController = TextEditingController();

  final selectedCategory = 'Semua'.obs;
  final searchQuery = ''.obs;
  final sortBy = 'default'.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final categories = ['Semua', 'Running', 'Casual', 'Basketball', 'Lifestyle'];

  final RxList<ProductModel> products = <ProductModel>[].obs;

  Worker? _searchWorker;

  int get cartCount => cartController.totalItems;

  int get wishlistCount => wishlistController.count;

  List<ProductModel> get filteredProducts {
    final result = products.where((product) {
      final categoryMatch =
          selectedCategory.value == 'Semua' ||
          product.category.toLowerCase() ==
              selectedCategory.value.toLowerCase();

      final keyword = searchQuery.value.trim().toLowerCase();

      final searchMatch =
          keyword.isEmpty ||
          product.title.toLowerCase().contains(keyword) ||
          product.category.toLowerCase().contains(keyword) ||
          product.description.toLowerCase().contains(keyword);

      return categoryMatch && searchMatch;
    }).toList();

    switch (sortBy.value) {
      case 'price_low':
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }

    return result;
  }

  bool get hasActiveFilters =>
      selectedCategory.value != 'Semua' ||
      searchQuery.value.isNotEmpty ||
      sortBy.value != 'default';

  @override
  void onInit() {
    super.onInit();

    _searchWorker = debounce<String>(
      searchQuery,
      (_) {},
      time: const Duration(milliseconds: 300),
    );

    fetchProducts();
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void updateSearch(String value) {
    onSearchChanged(value);
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void changeCategory(String category) {
    selectCategory(category);
  }

  void setSortBy(String value) {
    sortBy.value = value;
  }

  void resetFilters() {
    clearSearch();
    selectedCategory.value = 'Semua';
    sortBy.value = 'default';
  }

  Future<void> fetchProducts() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _productRepository.getProducts();

      switch (result) {
        case Success<List<ProductModel>, String>(:final data):
          products.assignAll(data);

          if (_productRepository.isOffline) {
            Get.snackbar(
              'Mode Offline',
              'Menampilkan ${data.length} produk dari penyimpanan lokal.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xFFEF4444),
              colorText: Colors.white,
            );
          } else {
            Get.snackbar(
              'Katalog Diperbarui',
              'Berhasil memuat ${data.length} produk.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xFF10B981),
              colorText: Colors.white,
            );
          }

        case Failure<List<ProductModel>, String>(:final error):
          errorMessage.value = error;

          Get.snackbar(
            'Gagal Memuat Produk',
            error,
            snackPosition: SnackPosition.BOTTOM,
          );
      }
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  bool isFavorite(String productId) {
    return wishlistController.isFavorite(productId);
  }

  void toggleFavorite(String productId) {
    ProductModel? selectedProduct;

    for (final product in products) {
      if (product.id == productId) {
        selectedProduct = product;
        break;
      }
    }

    if (selectedProduct != null) {
      wishlistController.toggleFavorite(selectedProduct);
    }
  }

  void openDetail(ProductModel product) {
    Get.toNamed('/detail', arguments: product.toJson());
  }

  Future<void> showSortAndFilter() async {
    final selectedSort = sortBy.value;
    final selectedCat = selectedCategory.value;

    final result = await Get.bottomSheet<String>(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Get.theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    'Filter & Urutkan',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Kategori',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: categories.map((category) {
                    return ChoiceChip(
                      label: Text(category),
                      selected: selectedCat == category,
                      onSelected: (_) => Get.back(result: category),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Urutkan berdasarkan',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...[
                  ('default', 'Rekomendasi'),
                  ('price_low', 'Harga terendah'),
                  ('price_high', 'Harga tertinggi'),
                  ('rating', 'Rating tertinggi'),
                ].map((option) {
                  final isSelected = selectedSort == option.$1;

                  return InkWell(
                    onTap: () => Get.back(result: option.$1),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: isSelected
                                ? const Color(0xFF4F46E5)
                                : Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Text(option.$2),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Get.back(result: 'reset'),
                    child: const Text('Reset Filter'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );

    if (result == 'reset') {
      resetFilters();
    } else if (result != null && categories.contains(result)) {
      selectCategory(result);
    } else if (result != null &&
        ['default', 'price_low', 'price_high', 'rating'].contains(result)) {
      setSortBy(result);
    }
  }

  Future<void> showSizeSelector(ProductModel product) async {
    String selectedSize = '42';

    final result = await Get.dialog<String>(
      AlertDialog(
        title: const Text('Pilih Ukuran'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['39', '40', '41', '42', '43', '44'].map((size) {
                return ChoiceChip(
                  label: Text(size),
                  selected: selectedSize == size,
                  onSelected: (_) {
                    setState(() => selectedSize = size);
                  },
                );
              }).toList(),
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Get.back(result: selectedSize),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );

    if (result != null) {
      await cartController.addItem(product: product, quantity: 1, size: result);
    }
  }
}
