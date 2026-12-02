import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pharmacy_pickup/l10n/app_localizations.dart';
import 'package:pharmacy_pickup/presentation/core/currency_formatter.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/app_bar_actions.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/product_image_badge.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/state_views.dart';
import 'package:pharmacy_pickup/presentation/features/cart/view_models/cart_view_model.dart';
import '../view_models/product_details_view_model.dart';

/// Screen 4: Product Details with quantity picker and Add to Cart action.
class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({
    required this.productId,
    super.key,
  });

  final String productId;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final productAsync = ref.watch(productDetailsProvider(widget.productId));
    final languageCode = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productDetailsTitle),
        actions: const [AppBarUtilityActions()],
      ),
      body: productAsync.when(
        loading: () => const LoadingStateView(),
        error: (error, _) => ErrorStateView(
          onRetry: () => ref.invalidate(productDetailsProvider(widget.productId)),
          subtitle: error.toString(),
        ),
        data: (product) {
          if (product == null) {
            return EmptyStateView(
              icon: Icons.help_outline,
              title: l10n.productNotFound,
              subtitle: l10n.emptyCatalogueSubtitle,
              actionLabel: l10n.browseCatalogue,
              onAction: () => context.go('/catalogue'),
            );
          }

          final name = product.localizedName(languageCode);
          final category = product.localizedCategory(languageCode);
          final description = product.localizedDescription(languageCode);

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: ProductImageBadge(
                          product: product,
                          size: 112,
                          heroTagPrefix: 'catalogue',
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(label: Text(category)),
                          Chip(
                            avatar: Icon(
                              product.inStock
                                  ? Icons.check_circle_outline
                                  : Icons.cancel_outlined,
                              size: 18,
                              color: product.inStock
                                  ? scheme.primary
                                  : scheme.error,
                            ),
                            label: Text(
                              product.inStock ? l10n.inStock : l10n.outOfStock,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        name,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            CurrencyFormatter.formatInr(product.priceInr),
                            style: textTheme.headlineMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '• ${product.packSize}',
                            style: textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        description,
                        style: textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l10n.demoBanner,
                          style: textTheme.labelMedium?.copyWith(
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Text(
                            l10n.quantityLabel,
                            style: textTheme.titleMedium,
                          ),
                          const Spacer(),
                          Semantics(
                            button: true,
                            label: l10n.decreaseQuantity(name),
                            child: IconButton.outlined(
                              onPressed: _quantity > 1
                                  ? () => setState(() => _quantity--)
                                  : null,
                              icon: const Icon(Icons.remove),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              '$_quantity',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: l10n.increaseQuantity(name),
                            child: IconButton.outlined(
                              onPressed: _quantity < 10
                                  ? () => setState(() => _quantity++)
                                  : null,
                              icon: const Icon(Icons.add),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: Semantics(
                      button: true,
                      label: l10n.addToCart,
                      child: FilledButton.icon(
                        key: const Key('detailsAddToCartButton'),
                        onPressed: product.inStock
                            ? () async {
                                await ref
                                    .read(cartViewModelProvider.notifier)
                                    .addProduct(product, quantity: _quantity);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.addedToCart(name)),
                                      action: SnackBarAction(
                                        label: l10n.viewCart,
                                        onPressed: () => context.go('/cart'),
                                      ),
                                    ),
                                  );
                              }
                            : null,
                        icon: const Icon(Icons.add_shopping_cart),
                        label: Text(
                          '${l10n.addToCart} • ${CurrencyFormatter.formatInr(product.priceInr * _quantity)}',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
