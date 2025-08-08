import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/product_repository.dart';
import '../models/product.dart';

enum LoadingState {
  initial,
  loadingFromCache,
  fetchingFromNetwork,
  loaded,
  error,
}

class ProductController extends GetxController {
  final ProductRepository _repository = ProductRepository();

  final RxList<Product> products = <Product>[].obs;
  final Rx<LoadingState> loadingState = LoadingState.initial.obs;
  final RxString errorMessage = ''.obs;

  StreamSubscription<List<Product>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  @override
  void onClose() {
    _subscription?.cancel();
    _repository.dispose();
    super.onClose();
  }

  Future<void> loadProducts() async {
    loadingState.value = LoadingState.loadingFromCache;
    errorMessage.value = '';

    try {
      _subscription = _repository.getProducts().listen(
        (productsList) {
          products.value = productsList;
          if (loadingState.value == LoadingState.loadingFromCache) {
            loadingState.value = LoadingState.fetchingFromNetwork;
          } else {
            loadingState.value = LoadingState.loaded;
          }
        },
        onError: (error) {
          loadingState.value = LoadingState.error;
          errorMessage.value = error.toString();
        },
      );
    } catch (e) {
      loadingState.value = LoadingState.error;
      errorMessage.value = e.toString();
    }
  }

  Future<void> refreshProducts() async {
    loadingState.value = LoadingState.fetchingFromNetwork;
    errorMessage.value = '';

    try {
      final productsList = await _repository.refreshProducts();
      products.value = productsList;
      loadingState.value = LoadingState.loaded;
    } catch (e) {
      loadingState.value = LoadingState.error;
      errorMessage.value = e.toString();
    }
  }

  String getStatusMessage() {
    switch (loadingState.value) {
      case LoadingState.initial:
        return 'Initializing...';
      case LoadingState.loadingFromCache:
        return 'Loading from cache...';
      case LoadingState.fetchingFromNetwork:
        return 'Fetching from network...';
      case LoadingState.loaded:
        return 'Up-to-date';
      case LoadingState.error:
        return 'Error occurred';
    }
  }

  Color getStatusColor() {
    switch (loadingState.value) {
      case LoadingState.initial:
      case LoadingState.loadingFromCache:
      case LoadingState.fetchingFromNetwork:
        return Colors.orange;
      case LoadingState.loaded:
        return Colors.green;
      case LoadingState.error:
        return Colors.red;
    }
  }

  IconData getStatusIcon() {
    switch (loadingState.value) {
      case LoadingState.initial:
      case LoadingState.loadingFromCache:
      case LoadingState.fetchingFromNetwork:
        return Icons.sync;
      case LoadingState.loaded:
        return Icons.check_circle;
      case LoadingState.error:
        return Icons.error;
    }
  }

  bool get isLoading =>
      loadingState.value == LoadingState.loadingFromCache ||
      loadingState.value == LoadingState.fetchingFromNetwork;

  bool get hasError => loadingState.value == LoadingState.error;

  bool get isLoaded => loadingState.value == LoadingState.loaded;

  bool get isInitial => loadingState.value == LoadingState.initial;
}
