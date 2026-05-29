import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/shipping_address.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_typography.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/custom_input_field.dart';

class ShippingAddressScreen extends StatefulWidget {
  const ShippingAddressScreen({super.key});

  @override
  State<ShippingAddressScreen> createState() => _ShippingAddressScreenState();
}

class _ShippingAddressScreenState extends State<ShippingAddressScreen> {
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  Future<void> _saveAddress({
    ShippingAddress? existingAddress,
    required String name,
    required String addressLine,
    required String city,
    required String zipCode,
    required String country,
    required bool isDefault,
  }) async {
    if (_uid == null) return;

    final batch = FirebaseFirestore.instance.batch();
    final addressesRef = FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('addresses');

    // If setting as default, set all other addresses' isDefault to false
    if (isDefault) {
      final existingDefaults = await addressesRef.where('isDefault', isEqualTo: true).get();
      for (var doc in existingDefaults.docs) {
        if (existingAddress == null || doc.id != existingAddress.id) {
          batch.update(doc.reference, {'isDefault': false});
        }
      }
    }

    final docRef = existingAddress == null ? addressesRef.doc() : addressesRef.doc(existingAddress.id);
    final newAddress = ShippingAddress(
      id: docRef.id,
      name: name,
      addressLine: addressLine,
      city: city,
      zipCode: zipCode,
      country: country,
      isDefault: isDefault,
    );

    batch.set(docRef, newAddress.toMap(), SetOptions(merge: true));
    await batch.commit();
  }

  Future<void> _deleteAddress(String addressId) async {
    if (_uid == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('addresses')
        .doc(addressId)
        .delete();
  }

  void _showAddressDialog({ShippingAddress? address}) {
    final nameController = TextEditingController(text: address?.name ?? '');
    final addressController = TextEditingController(text: address?.addressLine ?? '');
    final cityController = TextEditingController(text: address?.city ?? '');
    final zipController = TextEditingController(text: address?.zipCode ?? '');
    final countryController = TextEditingController(text: address?.country ?? '');
    bool isDefault = address?.isDefault ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 24,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      address == null ? 'Add Shipping Address' : 'Edit Shipping Address',
                      style: AppTypography.headlineSm.copyWith(color: AppColors.onSurface),
                    ),
                    const SizedBox(height: 24),
                    CustomInputField(
                      label: 'Full Name',
                      hintText: 'Enter your full name',
                      controller: nameController,
                    ),
                    const SizedBox(height: 16),
                    CustomInputField(
                      label: 'Street Address',
                      hintText: 'Enter street address',
                      controller: addressController,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomInputField(
                            label: 'City',
                            hintText: 'City name',
                            controller: cityController,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomInputField(
                            label: 'ZIP Code',
                            hintText: 'Zip code',
                            controller: zipController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomInputField(
                      label: 'Country',
                      hintText: 'Country name',
                      controller: countryController,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Checkbox(
                          value: isDefault,
                          onChanged: (val) {
                            setModalState(() {
                              isDefault = val ?? false;
                            });
                          },
                        ),
                        Text(
                          'Set as default shipping address',
                          style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    PrimaryButton(
                      text: address == null ? 'Save Address' : 'Update Address',
                      onPressed: () async {
                        final name = nameController.text.trim();
                        final addr = addressController.text.trim();
                        final city = cityController.text.trim();
                        final zip = zipController.text.trim();
                        final country = countryController.text.trim();

                        if (name.isEmpty || addr.isEmpty || city.isEmpty || zip.isEmpty || country.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please fill all fields')),
                          );
                          return;
                        }

                        Navigator.pop(context);
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Saving address...'), duration: Duration(milliseconds: 500)),
                        );

                        await _saveAddress(
                          existingAddress: address,
                          name: name,
                          addressLine: addr,
                          city: city,
                          zipCode: zip,
                          country: country,
                          isDefault: isDefault,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_uid == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Shipping Addresses',
          style: AppTypography.headlineSm.copyWith(color: AppColors.onSurface),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(_uid)
            .collection('addresses')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_off_outlined, size: 64, color: AppColors.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text(
                    'No shipping addresses saved.',
                    style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            );
          }

          final addresses = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            if (data['id'] == null) {
              data['id'] = doc.id;
            }
            return ShippingAddress.fromMap(data);
          }).toList();

          // Sort defaults to the top
          addresses.sort((a, b) => (b.isDefault ? 1 : 0).compareTo(a.isDefault ? 1 : 0));

          return ListView.builder(
            padding: const EdgeInsets.all(24.0),
            itemCount: addresses.length,
            itemBuilder: (context, index) {
              final addr = addresses[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: addr.isDefault ? AppColors.primary : AppColors.outlineVariant,
                    width: addr.isDefault ? 2.0 : 1.0,
                  ),
                ),
                color: AppColors.surface,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            addr.name,
                            style: AppTypography.titleMd.copyWith(color: AppColors.onSurface),
                          ),
                          const SizedBox(width: 8),
                          if (addr.isDefault)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Default',
                                style: AppTypography.labelMd.copyWith(color: AppColors.primary),
                              ),
                            ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.onSurfaceVariant),
                            onPressed: () => _showAddressDialog(address: addr),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Address'),
                                  content: const Text('Are you sure you want to delete this address?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('Delete', style: TextStyle(color: AppColors.error)),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await _deleteAddress(addr.id);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        addr.addressLine,
                        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${addr.city}, ${addr.zipCode}',
                        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        addr.country,
                        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddressDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
    );
  }
}
