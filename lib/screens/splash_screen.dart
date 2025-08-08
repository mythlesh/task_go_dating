import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/database_helper.dart';
import '../controllers/product_controller.dart';
import 'product_list_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _hasCache = false;

  @override
  void initState() {
    super.initState();
    _checkCacheAndNavigate();
  }

  void _checkCacheAndNavigate() async {
    final dbHelper = DatabaseHelper();
    final hasValidCache = await dbHelper.isCacheValid();

    setState(() {
      _hasCache = hasValidCache;
    });

    await Future.delayed(const Duration(seconds: 1));
    if (!hasValidCache) {
      final controller = Get.find<ProductController>();
      await controller.refreshProducts();
    }
    if (mounted) {
      Get.off(() => const ProductListScreen());
    }
    // final controller = Get.find<ProductController>();

    // try {
    //   await controller.refreshProducts();
    // } catch (e) {
    //   log("$e");
    // }

    // if (mounted) {
    //   Get.off(() => const ProductListScreen());
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shopping_bag,
                size: 60,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 30),
            Text(
              'Task Go Dating',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _hasCache ? 'Loading from cache...' : 'Fetching from network...',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 50),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
