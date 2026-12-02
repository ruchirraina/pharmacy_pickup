import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pharmacy_pickup/domain/models/product.dart';
import 'package:pharmacy_pickup/l10n/app_localizations.dart';
import 'package:pharmacy_pickup/presentation/core/currency_formatter.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/app_bar_actions.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/product_image_badge.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/state_views.dart';
import 'package:pharmacy_pickup/presentation/features/cart/view_models/cart_view_model.dart';
import '../view_models/catalogue_view_model.dart';

/// Screen 2: Browse OTC pharmacy products in a switchable grid or list view.
class CatalogueScreen extends ConsumerWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(catalogueViewModelProvider);
    final vm = ref.read(catalogueViewModelProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.catalogueTitle),
            Text(
              l10n.storeSubtitle,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        actions: [
          Semantics(
            button: true,
            label: l10n.toggleViewMode,
            child: IconButton(
              tooltip: l10n.toggleViewMode,
              icon: Icon(
                state.isGridView ? Icons.view_list_outlined : Icons.grid_view_outlined,
              ),
              onPressed: vm.toggleViewMode,
            ),
          ),
          const AppBarUtilityActions(),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: scheme.secondaryContainer.withValues(alpha: 0.55),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              l10n.demoBanner,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: state.products.when(
              loading: () => const LoadingStateView(),
              error: (error, _) => ErrorStateView(
                onRetry: () => vm.loadProducts(forceRefresh: true),
                subtitle: error.toString(),
              ),
              data: (allProducts) {
                if (allProducts.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.medication_outlined,
                    title: l10n.emptyCatalogueTitle,
                    subtitle: l10n.emptyCatalogueSubtitle,
                    actionLabel: l10n.retry,
                    onAction: () => vm.loadProducts(forceRefresh: true),
                  );
                }

                final categories = state.availableCategories;
                final filtered = state.filteredProducts;

                return RefreshIndicator(
                  onRefresh: () async {
                    final refreshed = await vm.refreshProducts();
                    if (!refreshed && context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(content: Text(l10n.refreshFailedMessage)),
                        );
                    }
                  },
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 56,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(l10n.allCategories),
                                  selected: state.selectedCategory == null,
                                  onSelected: (_) => vm.selectCategory(null),
                                ),
                              ),
                              for (final category in categories)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Text(
                                      allProducts
                                          .firstWhere(
                                            (p) => p.category == category,
                                          )
                                          .localizedCategory(languageCode),
                                    ),
                                    selected: state.selectedCategory == category,
                                    onSelected: (_) =>
                                        vm.selectCategory(category),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        sliver: state.isGridView
                            ? SliverGrid(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) => _ProductGridCard(
                                    product: filtered[index],
                                    onTap: () => context.push(
                                      '/product/${filtered[index].id}',
                                    ),
                                    onAddToCart: () => _addToCart(
                                      context,
                                      ref,
                                      filtered[index],
                                    ),
                                  ),
                                  childCount: filtered.length,
                                ),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 0.72,
                                ),
                              )
                            : SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: _ProductListTile(
                                      product: filtered[index],
                                      onTap: () => context.push(
                                        '/product/${filtered[index].id}',
                                      ),
                                      onAddToCart: () => _addToCart(
                                        context,
                                        ref,
                                        filtered[index],
                                      ),
                                    ),
                                  ),
                                  childCount: filtered.length,
                                ),
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addToCart(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    await ref.read(cartViewModelProvider.notifier).addProduct(product);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.addedToCart(product.localizedName(languageCode))),
          action: SnackBarAction(
            label: l10n.viewCart,
            onPressed: () => context.go('/cart'),
          ),
        ),
      );
  }
}

class _ProductGridCard extends StatelessWidget {
  const _ProductGridCard({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final name = product.localizedName(languageCode);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('productCard-${product.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ProductImageBadge(
                  product: product,
                  size: 64,
                  heroTagPrefix: 'catalogue',
                ),
              ),
              const SizedBox(height: 10),
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                product.packSize,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    CurrencyFormatter.formatInr(product.priceInr),
                    style: textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: '${l10n.addToCart}: $name',
                    child: IconButton.filledTonal(
                      key: Key('quickAdd-${product.id}'),
                      tooltip: l10n.addToCart,
                      onPressed: product.inStock ? onAddToCart : null,
                      icon: const Icon(Icons.add_shopping_cart, size: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductListTile extends StatelessWidget {
  const _ProductListTile({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final name = product.localizedName(languageCode);
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: Key('productListTile-${product.id}'),
        onTap: onTap,
        leading: ProductImageBadge(
          product: product,
          size: 48,
          heroTagPrefix: 'catalogue-list',
        ),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${product.packSize} • ${CurrencyFormatter.formatInr(product.priceInr)}',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        trailing: Semantics(
          button: true,
          label: '${l10n.addToCart}: $name',
          child: FilledButton.tonalIcon(
            onPressed: product.inStock ? onAddToCart : null,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.addToCart),
          ),
        ),
      ),
    );
  }
}
