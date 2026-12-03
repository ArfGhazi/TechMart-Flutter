import 'package:cloud_firestore/cloud_firestore.dart';

import 'order_item_model.dart';

class FirestoreOrderModel {
  final String id;
  final String userId;
  final DateTime createdAt;
  final String customerName;
  final String phone;
  final String address;
  final List<OrderItemModel> items;
  final String courier;
  final String paymentMethod;
  final int subtotal;
  final int tax;
  final int shippingFee;
  final int discount;
  final int total;
  final String status;

  const FirestoreOrderModel({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.items,
    required this.courier,
    required this.paymentMethod,
    required this.subtotal,
    required this.tax,
    required this.shippingFee,
    required this.discount,
    required this.total,
    this.status = 'Diproses',
  });

  /// Mengubah pesanan menjadi data yang siap disimpan ke Firestore.
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'items': items.map((item) => item.toMap()).toList(),
      'courier': courier,
      'paymentMethod': paymentMethod,
      'subtotal': subtotal,
      'tax': tax,
      'shippingFee': shippingFee,
      'discount': discount,
      'total': total,
      'status': status,
    };
  }

  /// Membaca data pesanan dari dokumen Firestore.
  factory FirestoreOrderModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? {};

    final rawCreatedAt = data['createdAt'];

    DateTime createdAt;

    if (rawCreatedAt is Timestamp) {
      createdAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      createdAt = rawCreatedAt;
    } else {
      createdAt = DateTime.now();
    }

    final rawItems = data['items'];

    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map(
                (item) =>
                    OrderItemModel.fromMap(Map<String, dynamic>.from(item)),
              )
              .toList()
        : <OrderItemModel>[];

    return FirestoreOrderModel(
      id: document.id,
      userId: data['userId']?.toString() ?? '',
      createdAt: createdAt,
      customerName: data['customerName']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      address: data['address']?.toString() ?? '',
      items: items,
      courier: data['courier']?.toString() ?? '',
      paymentMethod: data['paymentMethod']?.toString() ?? '',
      subtotal: (data['subtotal'] as num?)?.toInt() ?? 0,
      tax: (data['tax'] as num?)?.toInt() ?? 0,
      shippingFee: (data['shippingFee'] as num?)?.toInt() ?? 0,
      discount: (data['discount'] as num?)?.toInt() ?? 0,
      total: (data['total'] as num?)?.toInt() ?? 0,
      status: data['status']?.toString() ?? 'Diproses',
    );
  }
}
