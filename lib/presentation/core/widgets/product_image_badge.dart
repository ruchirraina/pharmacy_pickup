import 'package:material_ui/material_ui.dart';

import '../../../domain/models/product.dart';
import '../../../l10n/app_localizations.dart';

/// Displays an accessible, Hero-animated visual badge for an OTC product.
class ProductImageBadge extends StatelessWidget {
  const ProductImageBadge({
    required this.product,
    this.size = 56,
    this.heroTagPrefix = 'product',
    super.key,
  });

  final Product product;
  final double size;
  final String heroTagPrefix;

  IconData _iconFor(String name) {
    return switch (name) {
      'medication' => Icons.medication_outlined,
      'local_drink' => Icons.local_drink_outlined,
      'healing' => Icons.healing_outlined,
      'wb_sunny' => Icons.wb_sunny_outlined,
      'clean_hands' => Icons.clean_hands_outlined,
      'water_drop' => Icons.water_drop_outlined,
      'medical_services' => Icons.medical_services_outlined,
      'eco' => Icons.eco_outlined,
      'thermostat' => Icons.thermostat_outlined,
      'spa' => Icons.spa_outlined,
      _ => Icons.local_pharmacy_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final productName = product.localizedName(languageCode);

    return Hero(
      tag: '$heroTagPrefix-${product.id}',
      child: Semantics(
        image: true,
        label: l10n.productImageSemantics(productName),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(size * 0.28),
          ),
          child: Icon(
            _iconFor(product.iconName),
            size: size * 0.52,
            color: scheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
