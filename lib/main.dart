import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'providers/wishlist_provider.dart';
import 'providers/auth_provider.dart' as app_auth;
import 'utils/app_colors.dart';
import 'screens/auth/auth_wrapper.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/sign_up_screen.dart';
import 'screens/home/search_screen.dart';
import 'screens/home/saved_screen.dart';
import 'screens/product/product_listing_screen.dart';
import 'screens/product/product_details_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/checkout/checkout_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/shipping_address_screen.dart';
import 'screens/profile/my_orders_screen.dart';
import 'models/product.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => app_auth.AuthProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: const FashionApp(),
    ),
  );
}

class FashionApp extends StatelessWidget {
  final String? initialRoute;
  const FashionApp({super.key, this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fashion Store',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
      ),
      initialRoute: initialRoute ?? '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const AuthWrapper());
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case '/sign-up':
            return MaterialPageRoute(builder: (_) => const SignUpScreen());
          case '/home':
            return MaterialPageRoute(builder: (_) => const AuthWrapper());
          case '/search':
            return MaterialPageRoute(builder: (_) => const SearchScreen());
          case '/saved':
            return MaterialPageRoute(builder: (_) => const SavedScreen());
          case '/product-listing':
            final category = settings.arguments as String?;
            return MaterialPageRoute(
              builder: (_) => ProductListingScreen(category: category ?? 'All'),
            );
          case '/product-details':
            final product = settings.arguments as Product;
            return MaterialPageRoute(
              builder: (_) => ProductDetailsScreen(product: product),
            );
          case '/cart':
            return MaterialPageRoute(builder: (_) => const CartScreen());
          case '/checkout':
            return MaterialPageRoute(builder: (_) => const CheckoutScreen());
          case '/profile':
            return MaterialPageRoute(builder: (_) => const ProfileScreen());
          case '/shipping-addresses':
            return MaterialPageRoute(builder: (_) => const ShippingAddressScreen());
          case '/my-orders':
            return MaterialPageRoute(builder: (_) => const MyOrdersScreen());
          default:
            return MaterialPageRoute(builder: (_) => const AuthWrapper());
        }
      },
    );
  }
}
