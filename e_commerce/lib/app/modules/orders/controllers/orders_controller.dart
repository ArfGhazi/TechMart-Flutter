import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../data/local/auth_service.dart';
import '../../../data/models/firestore_order_model.dart';

class OrdersController extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthService authService = Get.find<AuthService>();

  final orders = <FirestoreOrderModel>[].obs;
  final selectedStatus = 'Semua'.obs;

  final isLoading = true.obs;
  final errorMessage = ''.obs;

  final filterTabs = ['Semua', 'Diproses', 'Dikirim', 'Selesai'];

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSubscription;

  @override
  void onInit() {
    super.onInit();
    listenToOrders();
  }

  void listenToOrders() {
    final userId = authService.currentUserId.value;

    if (userId.isEmpty) {
      orders.clear();
      isLoading.value = false;
      errorMessage.value = 'Silakan login untuk melihat riwayat pesanan.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    _ordersSubscription = firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen(
          (snapshot) {
            final loadedOrders = snapshot.docs
                .map(FirestoreOrderModel.fromFirestore)
                .toList();

            loadedOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

            orders.assignAll(loadedOrders);
            isLoading.value = false;
            errorMessage.value = '';
          },
          onError: (error) {
            isLoading.value = false;
            errorMessage.value =
                'Gagal memuat riwayat pesanan. Periksa koneksi dan akses database.';
          },
        );
  }

  List<FirestoreOrderModel> get filteredOrders {
    if (selectedStatus.value == 'Semua') {
      return orders.toList();
    }

    return orders
        .where((order) => order.status == selectedStatus.value)
        .toList();
  }

  void changeStatus(String status) {
    selectedStatus.value = status;
  }

  int get totalOrders => orders.length;

  @override
  void onClose() {
    _ordersSubscription?.cancel();
    super.onClose();
  }
}
