import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pharmacy_pickup/domain/models/cart_item.dart';
import 'package:pharmacy_pickup/l10n/app_localizations.dart';
import 'package:pharmacy_pickup/presentation/core/currency_formatter.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/app_bar_actions.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/product_image_badge.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/state_views.dart';
import '../view_models/cart_view_model.dart';

/// Screen 5: SQLite-persisted pickup cart with quantity updates and total in ₹.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final cartAsync = ref.watch(cartViewModelProvider);
    final totalInr = ref.watch(cartTotalInrProvider);
    final itemCount = ref.watch(cartItemCountProvider);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cartTitle),
        actions: const [AppBarUtilityActions()],
      ),
      body: cartAsync.when(
        loading: () => const LoadingStateView(),
        error: (error, _) => ErrorStateView(
          onRetry: () => ref.read(cartViewModelProvider.notifier).loadCart(),
          subtitle: error.toString(),
        ),
        data: (items) {
          if (items.isEmpty) {
            return EmptyStateView(
              icon: Icons.shopping_bag_outlined,
              title: l10n.emptyCartTitle,
              subtitle: l10n.emptyCartSubtitle,
              actionLabel: l10n.browseCatalogue,
              onAction: () => context.go('/catalogue'),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _CartItemCard(
                    item: items[index],
                    onDecrement: () => ref
                        .read(cartViewModelProvider.notifier)
                        .updateQuantity(
                          items[index].product.id,
                          items[index].quantity - 1,
                        ),
                    onIncrement: () => ref
                        .read(cartViewModelProvider.notifier)
                        .updateQuantity(
                          items[index].product.id,
                          items[index].quantity + 1,
                        ),
                    onRemove: () => ref
                        .read(cartViewModelProvider.notifier)
                        .removeItem(items[index].product.id),
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  border: Border(
                    top: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.totalPayableAtCounter,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.itemsCount(itemCount),
                                  style: textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            CurrencyFormatter.formatInr(totalInr),
                            key: const Key('cartTotalPrice'),
                            style: textTheme.headlineSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        button: true,
                        label: l10n.proceedToPickup,
                        child: FilledButton.icon(
                          key: const Key('proceedToPickupButton'),
                          onPressed: () => context.push('/pickup-form'),
                          icon: const Icon(Icons.event_available_outlined),
                          label: Text(l10n.proceedToPickup),
                        ),
                      ),
                    ],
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

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.onDecrement,
    required this.onIncrement,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final name = item.product.localizedName(languageCode);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ProductImageBadge(
              product: item.product,
              size: 52,
              heroTagPrefix: 'cart',
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${CurrencyFormatter.formatInr(item.product.priceInr)} • ${item.product.packSize}',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Semantics(
                        button: true,
                        label: l10n.decreaseQuantity(name),
                        child: IconButton.outlined(
                          key: Key('decrement-${item.product.id}'),
                          visualDensity: VisualDensity.compact,
                          onPressed: onDecrement,
                          icon: const Icon(Icons.remove, size: 18),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '${item.quantity}',
                          key: Key('quantity-${item.product.id}'),
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: l10n.increaseQuantity(name),
                        child: IconButton.outlined(
                          key: Key('increment-${item.product.id}'),
                          visualDensity: VisualDensity.compact,
                          onPressed: onIncrement,
                          icon: const Icon(Icons.add, size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Semantics(
                  button: true,
                  label: l10n.removeItem(name),
                  child: IconButton(
                    key: Key('remove-${item.product.id}'),
                    tooltip: l10n.removeItem(name),
                    onPressed: onRemove,
                    icon: Icon(Icons.delete_outline, color: scheme.error),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.formatInr(item.lineTotal),
                  style: textTheme.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
