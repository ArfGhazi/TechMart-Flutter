import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

import '../controllers/cart_controller.dart';

class CartView extends GetView<CartController> {
  const CartView({super.key});

  String formatRupiah(num value) {
    final number = value.toInt().toString();
    final result = StringBuffer();

    for (int i = 0; i < number.length; i++) {
      result.write(number[i]);
      final remaining = number.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return 'Rp ${result.toString()}';
  }

  Future<bool> _confirmDelete(String title) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text(title),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Obx(
          () => Text(
            'Keranjang Belanja (${controller.totalItems})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'Hapus item terpilih',
              icon: const Icon(
                Icons.delete_sweep_outlined,
                color: AppColors.error,
              ),
              onPressed: controller.selectedItemIds.isEmpty
                  ? null
                  : () async {
                      final confirmed = await _confirmDelete(
                        'Hapus semua produk yang dipilih?',
                      );

                      if (confirmed) {
                        await controller.removeSelectedItemsAsync();
                      }
                    },
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 85,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Keranjang Masih Kosong',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Yuk, temukan produk favoritmu!'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    child: const Text('Mulai Belanja'),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            CheckboxListTile(
              value: controller.isAllSelected,
              onChanged: (value) => controller.toggleSelectAll(value ?? false),
              title: const Text(
                'Pilih Semua',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              secondary: Text(
                '${controller.selectedItemIds.length}/${controller.items.length}',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: controller.items.length,
                separatorBuilder: (_, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = controller.items[index];
                  final product = item.product;
                  final selected = controller.selectedItemIds.contains(item.id);

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceCard : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: selected,
                          onChanged: (value) {
                            controller.toggleSelectItem(
                              item.id,
                              value ?? false,
                            );
                          },
                        ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 72,
                            height: 82,
                            color: isDark
                                ? const Color(0xFF1E293B)
                                : const Color(0xFFF1F5F9),
                            child: product.imageUrl.isEmpty
                                ? const Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 30,
                                  )
                                : Image.network(
                                    product.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, error, stackTrace) =>
                                        const Icon(
                                          Icons.broken_image_outlined,
                                          size: 30,
                                        ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Size ${item.size}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                formatRupiah(product.price),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  _quantityButton(
                                    icon: Icons.remove_rounded,
                                    isDark: isDark,
                                    onTap: () async {
                                      if (item.quantity == 1) {
                                        final confirmed = await _confirmDelete(
                                          'Hapus ${product.title} dari keranjang?',
                                        );

                                        if (confirmed) {
                                          await controller.removeItem(item.id);
                                        }
                                      } else {
                                        await controller.decreaseQuantity(
                                          item.id,
                                        );
                                      }
                                    },
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      '${item.quantity}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  _quantityButton(
                                    icon: Icons.add_rounded,
                                    isDark: isDark,
                                    onTap: () =>
                                        controller.increaseQuantity(item.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Hapus Produk',
                          onPressed: () async {
                            final confirmed = await _confirmDelete(
                              'Hapus ${product.title} dari keranjang?',
                            );

                            if (confirmed) {
                              await controller.removeItem(item.id);
                            }
                          },
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
      bottomNavigationBar: Obx(() {
        if (controller.items.isEmpty) {
          return const SizedBox.shrink();
        }

        final hasSelected = controller.selectedItems.isNotEmpty;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 60 : 15),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _summaryRow(
                  title: 'Item dipilih',
                  value: '${controller.selectedItemCount}',
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                _summaryRow(
                  title: 'Subtotal',
                  value: formatRupiah(controller.subtotal),
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                _summaryRow(
                  title: 'PPN (11%)',
                  value: formatRupiah(controller.tax),
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                _summaryRow(
                  title: 'Ongkos Kirim',
                  value: controller.shippingFee == 0
                      ? 'GRATIS'
                      : formatRupiah(controller.shippingFee),
                  isDark: isDark,
                  valueColor: controller.shippingFee == 0
                      ? AppColors.success
                      : null,
                ),
                const Divider(height: 22),
                _summaryRow(
                  title: 'Total Pembayaran',
                  value: formatRupiah(controller.total),
                  isDark: isDark,
                  bold: true,
                  valueColor: AppColors.primary,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.payment_rounded),
                    label: const Text(
                      'Lanjut ke Pembayaran',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: hasSelected
                        ? () => Get.toNamed(Routes.CHECKOUT)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }

  Widget _summaryRow({
    required String title,
    required String value,
    required bool isDark,
    bool bold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: bold ? 15 : 13,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 18 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color:
                valueColor ??
                (isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary),
          ),
        ),
      ],
    );
  }
}
