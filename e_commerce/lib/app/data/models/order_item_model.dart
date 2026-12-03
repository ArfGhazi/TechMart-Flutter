import 'cart_item_model.dart';
import 'product_model.dart';

/// Snapshot produk ketika transaksi dibuat.
/// Data ini tidak berubah meskipun data produk di katalog berubah.
class OrderItemModel {
  final String productId;
  final String title;
  final String category;
  final int price;
  final double rating;
  final String imageUrl;
  final String description;
  final String size;
  final int quantity;

  const OrderItemModel({
    required this.productId,
    required this.title,
    required this.category,
    required this.price,
    required this.rating,
    required this.imageUrl,
    required this.description,
    required this.size,
    required this.quantity,
  });

  int get totalPrice => price * quantity;

  factory OrderItemModel.fromCartItem(CartItemModel item) {
    final ProductModel product = item.product;

    return OrderItemModel(
      productId: product.id,
      title: product.title,
      category: product.category,
      price: product.price,
      rating: product.rating,
      imageUrl: product.imageUrl,
      description: product.description,
      size: item.size,
      quantity: item.quantity,
    );
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: map['productId']?.toString() ?? '',
      title: map['title']?.toString() ?? 'Produk',
      category: map['category']?.toString() ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      imageUrl: map['imageUrl']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      size: map['size']?.toString() ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'title': title,
      'category': category,
      'price': price,
      'rating': rating,
      'imageUrl': imageUrl,
      'description': description,
      'size': size,
      'quantity': quantity,
      'totalPrice': totalPrice,
    };
  }
}
