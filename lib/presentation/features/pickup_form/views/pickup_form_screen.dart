import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pharmacy_pickup/l10n/app_localizations.dart';
import 'package:pharmacy_pickup/presentation/core/currency_formatter.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/app_bar_actions.dart';
import 'package:pharmacy_pickup/presentation/core/widgets/state_views.dart';
import 'package:pharmacy_pickup/presentation/features/cart/view_models/cart_view_model.dart';
import '../view_models/pickup_form_view_model.dart';

/// Screen 6: Validated pickup reservation form (name, phone, date/time).
class PickupFormScreen extends ConsumerStatefulWidget {
  const PickupFormScreen({super.key});

  @override
  ConsumerState<PickupFormScreen> createState() => _PickupFormScreenState();
}

class _PickupFormScreenState extends ConsumerState<PickupFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  DateTime? _selectedDateTime;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final initialDate = _selectedDateTime ?? now.add(const Duration(hours: 2));
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 14)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    setState(() => _selectedDateTime = combined);
    field.didChange(combined);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final items = ref.read(cartViewModelProvider).valueOrNull ?? const [];
    if (items.isEmpty || _selectedDateTime == null) return;

    final reservation = await ref
        .read(pickupFormViewModelProvider.notifier)
        .submitReservation(
          customerName: _nameController.text,
          phoneNumber: _phoneController.text,
          pickupDateTime: _selectedDateTime!,
          items: items,
        );

    if (!mounted || reservation == null) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.reservationSubmitted(reservation.id)),
        ),
      );
    context.go('/requests');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cartItems = ref.watch(cartViewModelProvider).valueOrNull ?? const [];
    final totalInr = ref.watch(cartTotalInrProvider);
    final submitState = ref.watch(pickupFormViewModelProvider);
    final languageCode = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pickupFormTitle),
        actions: const [AppBarUtilityActions()],
      ),
      body: cartItems.isEmpty
          ? EmptyStateView(
              icon: Icons.shopping_bag_outlined,
              title: l10n.emptyCartTitle,
              subtitle: l10n.emptyCartSubtitle,
              actionLabel: l10n.browseCatalogue,
              onAction: () => context.go('/catalogue'),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.pickupFormSubtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('pickupNameField'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.customerNameLabel,
                        hintText: l10n.customerNameHint,
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if ((value ?? '').trim().length < 2) {
                          return l10n.customerNameError;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('pickupPhoneField'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: l10n.phoneLabel,
                        hintText: l10n.phoneHint,
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                      validator: (value) {
                        final digits = (value ?? '')
                            .replaceAll(RegExp(r'[\s\-\+]'), '');
                        final normalized = digits.startsWith('91') &&
                                digits.length == 12
                            ? digits.substring(2)
                            : digits;
                        if (!RegExp(r'^[6-9]\d{9}$').hasMatch(normalized)) {
                          return l10n.phoneError;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    FormField<DateTime>(
                      initialValue: _selectedDateTime,
                      validator: (value) {
                        if (value == null ||
                            !value.isAfter(DateTime.now())) {
                          return l10n.pickupDateTimeError;
                        }
                        return null;
                      },
                      builder: (field) {
                        final formatted = _selectedDateTime == null
                            ? l10n.choosePickupDateTime
                            : DateFormat.yMMMd(languageCode)
                                .add_jm()
                                .format(_selectedDateTime!);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.pickupDateTimeLabel,
                              style: textTheme.labelLarge,
                            ),
                            const SizedBox(height: 6),
                            Semantics(
                              button: true,
                              label: l10n.choosePickupDateTime,
                              child: OutlinedButton.icon(
                                key: const Key('pickupDateTimeButton'),
                                onPressed: () => _pickDateTime(field),
                                icon: const Icon(Icons.schedule_outlined),
                                label: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(formatted),
                                ),
                              ),
                            ),
                            if (field.hasError) ...[
                              const SizedBox(height: 6),
                              Text(
                                field.errorText!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.error,
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.orderSummaryTitle,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (final item in cartItems)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item.quantity}x ${item.product.localizedName(languageCode)}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      CurrencyFormatter.formatInr(
                                        item.lineTotal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n.totalPayableAtCounter,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.formatInr(totalInr),
                                  style: textTheme.titleMedium?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (submitState.hasError) ...[
                      const SizedBox(height: 12),
                      Text(
                        submitState.error.toString(),
                        style: TextStyle(color: scheme.error),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Semantics(
                      button: true,
                      label: l10n.submitReservation,
                      child: FilledButton(
                        key: const Key('submitPickupFormButton'),
                        onPressed: submitState.isLoading ? null : _submit,
                        child: submitState.isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.submitReservation),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
