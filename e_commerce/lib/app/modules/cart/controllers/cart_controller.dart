import 'package:get/get.dart';

import '../../../data/local/cart_local_datasource.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/product_model.dart';

class CartController extends GetxController {
  CartController(this._cartDataSource);

  final CartLocalDataSource _cartDataSource;

  final RxList<CartItemModel> items = <CartItemModel>[].obs;
  final RxSet<String> selectedItemIds = <String>{}.obs;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  List<CartItemModel> get selectedItems =>
      items.where((item) => selectedItemIds.contains(item.id)).toList();

  int get selectedItemCount =>
      selectedItems.fold(0, (sum, item) => sum + item.quantity);

  bool get isAllSelected =>
      items.isNotEmpty && selectedItemIds.length == items.length;

  int get subtotal =>
      selectedItems.fold(0, (sum, item) => sum + item.totalPrice);

  int get tax => (subtotal * 0.11).round();

  int get shippingFee {
    if (selectedItems.isEmpty || subtotal >= 2000000) return 0;
    return 25000;
  }

  int get total => subtotal + tax + shippingFee;

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  Future<void> loadCart() async {
    items.assignAll(_cartDataSource.getCartItems());
    selectedItemIds.addAll(items.map((item) => item.id));
  }

  void toggleSelectItem(String itemId, bool selected) {
    if (selected) {
      selectedItemIds.add(itemId);
    } else {
      selectedItemIds.remove(itemId);
    }
  }

  void toggleSelectAll(bool selected) {
    if (selected) {
      selectedItemIds.addAll(items.map((item) => item.id));
    } else {
      selectedItemIds.clear();
    }
  }

  Future<void> addItem({
    required ProductModel product,
    required int quantity,
    required String size,
  }) async {
    final index = items.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );

    if (index != -1) {
      final updatedItem = items[index].copyWith(
        quantity: items[index].quantity + quantity,
      );

      items[index] = updatedItem;
      await _cartDataSource.saveCartItem(updatedItem);
      selectedItemIds.add(updatedItem.id);
    } else {
      final newItem = CartItemModel(
        product: product,
        quantity: quantity,
        size: size,
      );

      items.add(newItem);
      selectedItemIds.add(newItem.id);
      await _cartDataSource.saveCartItem(newItem);
    }

    Get.snackbar(
      'Berhasil',
      '${product.title} ditambahkan ke keranjang',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> increaseQuantity(String itemId) async {
    final index = items.indexWhere((item) => item.id == itemId);
    if (index == -1) return;

    final updatedItem = items[index].copyWith(
      quantity: items[index].quantity + 1,
    );

    items[index] = updatedItem;
    await _cartDataSource.saveCartItem(updatedItem);
  }

  Future<void> decreaseQuantity(String itemId) async {
    final index = items.indexWhere((item) => item.id == itemId);
    if (index == -1) return;

    final currentItem = items[index];

    if (currentItem.quantity > 1) {
      final updatedItem = currentItem.copyWith(
        quantity: currentItem.quantity - 1,
      );

      items[index] = updatedItem;
      await _cartDataSource.saveCartItem(updatedItem);
    } else {
      await removeItem(itemId);
    }
  }

  Future<void> removeItem(String itemId) async {
    items.removeWhere((item) => item.id == itemId);
    selectedItemIds.remove(itemId);
    await _cartDataSource.removeCartItem(itemId);
  }

  Future<void> removeSelectedItemsAsync() async {
    final ids = selectedItemIds.toList();

    for (final id in ids) {
      await _cartDataSource.removeCartItem(id);
    }

    items.removeWhere((item) => ids.contains(item.id));
    selectedItemIds.clear();
  }

  Future<void> clearCart() async {
    items.clear();
    selectedItemIds.clear();
    await _cartDataSource.clearCart();
  }
}
