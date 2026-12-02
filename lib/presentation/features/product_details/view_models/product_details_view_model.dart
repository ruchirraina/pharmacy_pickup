import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pharmacy_pickup/domain/models/product.dart';
import 'package:pharmacy_pickup/presentation/core/providers.dart';

/// Loads a single product by ID from the repository (with SQLite fallback).
final productDetailsProvider =
    FutureProvider.autoDispose.family<Product?, String>((ref, productId) {
  return ref.watch(productRepositoryProvider).getProductById(productId);
});
