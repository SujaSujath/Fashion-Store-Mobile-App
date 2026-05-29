import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_typography.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _imagePicker = ImagePicker();
  bool _isUploadingImage = false;

  // ── Edit name dialog ───────────────────────────────────────────────────────
  void _showEditProfileDialog(BuildContext context, String currentName, String uid) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            hintText: 'Enter your full name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .update({'name': newName});
                await FirebaseAuth.instance.currentUser?.updateDisplayName(newName);
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // ── Pick image → encode → save to Firestore ────────────────────────────────
  Future<void> _updateProfilePicture(String uid) async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 60,
    );
    if (picked == null) return;

    setState(() => _isUploadingImage = true);
    try {
      // XFile.readAsBytes() works on web and mobile (no dart:io needed)
      final Uint8List bytes = await picked.readAsBytes();
      final base64Image = base64Encode(bytes);

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'profilePicture': base64Image});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update picture: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  // ── Avatar widget ──────────────────────────────────────────────────────────
  Widget _buildAvatar(String? base64Image, String uid) {
    ImageProvider? imageProvider;
    if (base64Image != null && base64Image.isNotEmpty) {
      try {
        imageProvider = MemoryImage(base64Decode(base64Image));
      } catch (_) {
        imageProvider = null;
      }
    }

    return GestureDetector(
      onTap: _isUploadingImage ? null : () => _updateProfilePicture(uid),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainerHigh,
              border: Border.all(color: AppColors.outlineVariant, width: 2),
              image: imageProvider != null
                  ? DecorationImage(image: imageProvider, fit: BoxFit.cover)
                  : null,
            ),
            child: imageProvider == null
                ? const Icon(Icons.person, size: 50, color: AppColors.onSurfaceVariant)
                : null,
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
            child: _isUploadingImage
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.onPrimary,
                    ),
                  )
                : const Icon(Icons.camera_alt, size: 16, color: AppColors.onPrimary),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile',
          style: AppTypography.headlineSm.copyWith(color: AppColors.onSurface),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final user = auth.currentUser;
          if (user == null) {
            return const Center(child: Text('Please log in'));
          }

          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final data = snapshot.data?.data() as Map<String, dynamic>?;

              // Self-healing: create document for existing Auth-only users
              if (data == null) {
                FirebaseFirestore.instance.collection('users').doc(user.uid).set({
                  'name': user.displayName ?? 'Fashion Lover',
                  'email': user.email ?? '',
                  'createdAt': FieldValue.serverTimestamp(),
                });
                return const Center(child: CircularProgressIndicator());
              }

              final name = data['name'] ?? 'Fashion Lover';
              final email = data['email'] ?? '';
              final base64Image = data['profilePicture'] as String?;

              return ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  // ── Avatar ────────────────────────────────────────────────
                  Center(child: _buildAvatar(base64Image, user.uid)),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Tap to change photo',
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ),

                  // ── Name & Email ──────────────────────────────────────────
                  const SizedBox(height: 12),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          name,
                          style: AppTypography.titleMd.copyWith(color: AppColors.onSurface),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18, color: AppColors.primary),
                          onPressed: () => _showEditProfileDialog(context, name, user.uid),
                        ),
                      ],
                    ),
                  ),
                  Center(
                    child: Text(
                      email,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // ── Menu options ──────────────────────────────────────────
                  _buildProfileOption(Icons.shopping_bag_outlined, 'My Orders', onTap: () {
                    Navigator.pushNamed(context, '/my-orders');
                  }),
                  _buildProfileOption(Icons.favorite_border, 'Wishlist', onTap: () {
                    Navigator.pushReplacementNamed(context, '/saved');
                  }),
                  _buildProfileOption(Icons.location_on_outlined, 'Shipping Addresses', onTap: () {
                    Navigator.pushNamed(context, '/shipping-addresses');
                  }),
                  _buildProfileOption(Icons.payment, 'Payment Methods'),
                  _buildProfileOption(Icons.settings_outlined, 'Edit Profile Name', onTap: () {
                    _showEditProfileDialog(context, name, user.uid);
                  }),
                  const SizedBox(height: 32),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.error),
                    title: Text(
                      'Log Out',
                      style: AppTypography.titleMd.copyWith(color: AppColors.error),
                    ),
                    onTap: () async {
                      await context.read<AuthProvider>().logout();
                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                      }
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 3,
        onDestinationSelected: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/search');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/saved');
          }
        },
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryContainer,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.onSurface),
      title: Text(
        title,
        style: AppTypography.titleMd.copyWith(color: AppColors.onSurface),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
      onTap: onTap,
    );
  }
}
