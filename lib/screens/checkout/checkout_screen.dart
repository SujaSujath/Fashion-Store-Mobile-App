import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../models/shipping_address.dart';
import '../../models/order_model.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_typography.dart';
import '../../widgets/custom_input_field.dart';
import '../../widgets/primary_button.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDefaultAddress();
  }

  Future<void> _loadDefaultAddress() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final query = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .where('isDefault', isEqualTo: true)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty && mounted) {
        final addr = ShippingAddress.fromMap(query.docs.first.data());
        _nameController.text = addr.name;
        _addressController.text = addr.addressLine;
        _cityController.text = addr.city;
      }
    } catch (e) {
      // Ignore
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Checkout',
          style: AppTypography.headlineSm.copyWith(color: AppColors.onSurface),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Shipping Address', style: AppTypography.titleMd),
                  const SizedBox(height: 24),
                  CustomInputField(
                    label: 'Full Name',
                    hintText: 'Jane Doe',
                    controller: _nameController,
                  ),
                  const SizedBox(height: 16),
                  CustomInputField(
                    label: 'Address',
                    hintText: '123 Main St',
                    controller: _addressController,
                  ),
                  const SizedBox(height: 16),
                  CustomInputField(
                    label: 'City',
                    hintText: 'New York',
                    controller: _cityController,
                  ),
                  const SizedBox(height: 32),
                  Text('Payment Method', style: AppTypography.titleMd),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.outlineVariant),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.credit_card, color: AppColors.onSurface),
                        const SizedBox(width: 16),
                        Text('**** **** **** 1234', style: AppTypography.bodyMd),
                        const Spacer(),
                        const Icon(Icons.check_circle, color: AppColors.primary),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  PrimaryButton(
                    text: 'Place Order',
                    onPressed: () async {
                      final name = _nameController.text.trim();
                      final addr = _addressController.text.trim();
                      final city = _cityController.text.trim();

                      if (name.isEmpty || addr.isEmpty || city.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please fill all shipping details')),
                        );
                        return;
                      }

                      final uid = FirebaseAuth.instance.currentUser?.uid;
                      if (uid == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('User not authenticated')),
                        );
                        return;
                      }

                      final cartProvider = context.read<CartProvider>();
                      final cartItems = cartProvider.items.values.toList();
                      final total = cartProvider.totalAmount;

                      if (cartItems.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Your cart is empty')),
                        );
                        return;
                      }

                      // Show loading state
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => const Center(child: CircularProgressIndicator()),
                      );

                      try {
                        // Create and save Order
                        final orderRef = FirebaseFirestore.instance
                            .collection('orders')
                            .doc();

                        final order = OrderModel(
                          id: orderRef.id,
                          userId: uid,
                          items: cartItems,
                          totalAmount: total,
                          shippingName: name,
                          shippingAddress: addr,
                          shippingCity: city,
                          orderDate: DateTime.now(),
                          status: 'Processing',
                        );

                        // Save order and clear cart in Firestore
                        await orderRef.set(order.toMap());
                        await cartProvider.clear();

                        if (!context.mounted) return;
                        
                        // Close loading spinner
                        Navigator.pop(context);

                        // Show success dialog
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (BuildContext ctx) {
                            return AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              backgroundColor: AppColors.surface,
                              title: const Icon(
                                Icons.check_circle_outline,
                                color: AppColors.primary,
                                size: 64,
                              ),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Order Successful!',
                                    style: AppTypography.headlineSm.copyWith(color: AppColors.onSurface),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Your order has been placed successfully and is being processed.',
                                    style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                              actions: [
                                SizedBox(
                                  width: double.infinity,
                                  child: PrimaryButton(
                                    text: 'Back to Home',
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      } catch (e) {
                        // Close spinner and show error
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to place order: $e')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
