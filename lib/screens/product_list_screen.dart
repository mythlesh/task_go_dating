import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';
import '../models/product.dart';
import '../widgets/base_widgets.dart';

class ProductListScreen extends GetView<ProductController> {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Obx(
              () => BaseStatusIndicator(
                status: controller.getStatusMessage(),
                color: controller.getStatusColor(),
                icon: controller.getStatusIcon(),
              ),
            ),
          ),
          Obx(
            () => IconButton(
              onPressed: controller.isLoading
                  ? null
                  : controller.refreshProducts,
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh',
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Obx(() {
      if (controller.isInitial ||
          controller.loadingState.value == LoadingState.loadingFromCache) {
        return const BaseLoadingWidget(message: 'Loading from cache...');
      }

      if (controller.loadingState.value == LoadingState.fetchingFromNetwork) {
        return Column(
          children: [
            if (controller.products.isNotEmpty) ...[
              Expanded(child: _buildProductList()),
              Container(
                padding: const EdgeInsets.all(16),
                child: const BaseLoadingWidget(
                  message: 'Fetching from network...',
                ),
              ),
            ] else ...[
              const Expanded(
                child: BaseLoadingWidget(message: 'Fetching from network...'),
              ),
            ],
          ],
        );
      }

      if (controller.hasError) {
        return BaseErrorWidget(
          message: controller.errorMessage.value.isNotEmpty
              ? controller.errorMessage.value
              : 'An error occurred while loading products',
          onRetry: controller.loadProducts,
          retryText: 'Try Again',
        );
      }

      if (controller.products.isEmpty) {
        return const BaseEmptyWidget(
          message: 'No products available',
          icon: Icons.inventory_2_outlined,
        );
      }

      return _buildProductList();
    });
  }

  Widget _buildProductList() {
    return RefreshIndicator(
      onRefresh: controller.refreshProducts,
      child: Obx(
        () => ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: controller.products.length,
          itemBuilder: (context, index) {
            final product = controller.products[index];
            return _buildProductCard(product);
          },
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return BaseCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: Theme.of(Get.context!).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: product.inStock ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        product.inStock ? 'In Stock' : 'Out of Stock',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  product.description,
                  style: Theme.of(
                    Get.context!,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.star, size: 16, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          product.rating.toString(),
                          style: Theme.of(Get.context!).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${product.reviewCount})',
                          style: Theme.of(Get.context!).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: Theme.of(Get.context!).textTheme.titleMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(Get.context!).primaryColor,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
