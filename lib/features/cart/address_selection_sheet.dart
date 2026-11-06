import 'package:flutter/material.dart';

import '../../core/di.dart';
import '../../models/address.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/dimens.dart';
import '../../design_system/components/cards/foodx_card.dart';
import '../../design_system/components/buttons/foodx_button.dart';

class AddressSelectionSheet extends StatefulWidget {
  const AddressSelectionSheet({super.key});

  @override
  State<AddressSelectionSheet> createState() => _AddressSelectionSheetState();
}

class _AddressSelectionSheetState extends State<AddressSelectionSheet> {
  bool _isAddingNew = false;

  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalController = TextEditingController();
  bool _isDefault = false;

  @override
  void dispose() {
    _labelController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _address1Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalController.dispose();
    super.dispose();
  }

  void _saveAddress() {
    if (!_formKey.currentState!.validate()) return;

    final newAddress = Address(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      label: _labelController.text.trim(),
      recipientName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      addressLine1: _address1Controller.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      postalCode: _postalController.text.trim(),
      isDefault: _isDefault,
    );

    di.userController.addAddress(newAddress);
    setState(() {
      _isAddingNew = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(FoodXDimens.radiusLarge),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(FoodXDimens.lg),
              child: Row(
                children: [
                  Text(
                    _isAddingNew
                        ? 'Add New Address'
                        : 'Select Delivery Address',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Flexible(
              child: _isAddingNew ? _buildAddressForm() : _buildAddressList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressList() {
    return ListenableBuilder(
      listenable: di.userController,
      builder: (context, _) {
        final addresses = di.userController.currentUser?.savedAddresses ?? [];
        final selectedId = di.userController.selectedAddress?.id;

        if (addresses.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(FoodXDimens.xl),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_off_outlined,
                    size: 48,
                    color: FoodXColors.border,
                  ),
                  const SizedBox(height: FoodXDimens.md),
                  Text(
                    'No saved addresses',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: FoodXDimens.sm),
                  Text(
                    'Add an address to continue.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: FoodXDimens.xl),
                  FoodXButton(
                    text: 'Add Address',
                    onPressed: () => setState(() => _isAddingNew = true),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
          shrinkWrap: true,
          children: [
            ...addresses.map((address) {
              final isSelected = address.id == selectedId;
              return Padding(
                padding: const EdgeInsets.only(bottom: FoodXDimens.md),
                child: FoodXCard(
                  onTap: () {
                    di.userController.selectAddress(address);
                    Navigator.pop(context);
                  },
                  padding: const EdgeInsets.all(FoodXDimens.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: isSelected
                            ? FoodXColors.flame
                            : FoodXColors.border,
                      ),
                      const SizedBox(width: FoodXDimens.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    address.label.toUpperCase(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                if (address.isDefault) ...[
                                  const SizedBox(width: FoodXDimens.sm),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: FoodXColors.success.withAlpha(25),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'DEFAULT',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: FoodXColors.success,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              address.recipientName,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${address.addressLine1}\n${address.city}, ${address.state} ${address.postalCode}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: FoodXColors.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              address.phone,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: FoodXColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: FoodXColors.error,
                        ),
                        onPressed: () {
                          di.userController.removeAddress(address.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: FoodXDimens.sm),
            TextButton.icon(
              onPressed: () => setState(() => _isAddingNew = true),
              icon: const Icon(Icons.add),
              label: const Text('Add new address'),
              style: TextButton.styleFrom(foregroundColor: FoodXColors.flame),
            ),
            const SizedBox(height: FoodXDimens.xl),
          ],
        );
      },
    );
  }

  Widget _buildAddressForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: FoodXDimens.lg),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Label (Home, Work, etc.)',
              ),
              validator: (v) => v!.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: FoodXDimens.md),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Recipient Name'),
              validator: (v) => v!.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: FoodXDimens.md),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              validator: (v) =>
                  v!.trim().length < 10 ? 'Invalid phone number' : null,
            ),
            const SizedBox(height: FoodXDimens.md),
            TextFormField(
              controller: _address1Controller,
              decoration: const InputDecoration(labelText: 'Street Address'),
              validator: (v) => v!.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: FoodXDimens.md),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'City'),
                    validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: FoodXDimens.md),
                Expanded(
                  child: TextFormField(
                    controller: _stateController,
                    decoration: const InputDecoration(labelText: 'State'),
                    validator: (v) => v!.trim().isEmpty ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: FoodXDimens.md),
            TextFormField(
              controller: _postalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Postal Code'),
              validator: (v) => v!.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: FoodXDimens.md),
            SwitchListTile(
              title: const Text('Set as default address'),
              value: _isDefault,
              onChanged: (val) => setState(() => _isDefault = val),
              contentPadding: EdgeInsets.zero,
              activeTrackColor: FoodXColors.flame.withAlpha(100),
              activeThumbColor: FoodXColors.flame,
            ),
            const SizedBox(height: FoodXDimens.xl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _isAddingNew = false),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: FoodXDimens.md),
                Expanded(
                  child: FoodXButton(
                    text: 'Save Address',
                    onPressed: _saveAddress,
                  ),
                ),
              ],
            ),
            const SizedBox(height: FoodXDimens.xl),
          ],
        ),
      ),
    );
  }
}
