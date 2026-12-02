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
import 'package:pharmacy_pickup/presentation/features/catalogue/view_models/catalogue_view_model.dart';
import '../view_models/search_view_model.dart';

/// Screen 3: Search and filter OTC products by name or category.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final searchState = ref.watch(searchViewModelProvider);
    final vm = ref.read(searchViewModelProvider.notifier);
    final languageCode = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.searchTitle),
        actions: const [AppBarUtilityActions()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              key: const Key('searchInputField'),
              controller: _controller,
              onChanged: vm.setQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchState.query.isNotEmpty
                    ? Semantics(
                        button: true,
                        label: l10n.clearSearch,
                        child: IconButton(
                          tooltip: l10n.clearSearch,
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _controller.clear();
                            vm.clearQuery();
                          },
                        ),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: searchState.results.when(
              loading: () => const LoadingStateView(),
              error: (error, _) => ErrorStateView(
                onRetry: () => ref
                    .read(catalogueViewModelProvider.notifier)
                    .loadProducts(forceRefresh: true),
                subtitle: error.toString(),
              ),
              data: (results) {
                if (searchState.query.trim().isEmpty) {
                  return EmptyStateView(
                    icon: Icons.manage_search_rounded,
                    title: l10n.searchPromptTitle,
                    subtitle: l10n.searchPromptSubtitle,
                  );
                }

                if (results.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: l10n.searchNoResultsTitle,
                    subtitle: l10n.searchNoResultsSubtitle,
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Text(
                        l10n.searchResultsCount(results.length),
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final product = results[index];
                          return _SearchResultCard(
                            product: product,
                            languageCode: languageCode,
                            onTap: () =>
                                context.push('/product/${product.id}'),
                            onAdd: () => _addProduct(context, product),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addProduct(BuildContext context, Product product) async {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    await ref.read(cartViewModelProvider.notifier).addProduct(product);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.addedToCart(product.localizedName(languageCode))),
        ),
      );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.product,
    required this.languageCode,
    required this.onTap,
    required this.onAdd,
  });

  final Product product;
  final String languageCode;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = product.localizedName(languageCode);
    final category = product.localizedCategory(languageCode);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: ProductImageBadge(
          product: product,
          size: 48,
          heroTagPrefix: 'search',
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '$category • ${CurrencyFormatter.formatInr(product.priceInr)}',
        ),
        trailing: Semantics(
          button: true,
          label: '${l10n.addToCart}: $name',
          child: IconButton.filledTonal(
            tooltip: l10n.addToCart,
            onPressed: product.inStock ? onAdd : null,
            icon: const Icon(Icons.add_shopping_cart),
          ),
        ),
      ),
    );
  }
}
