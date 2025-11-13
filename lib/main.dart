import 'package:sample_demo/providers/cart_provider.dart';
import 'package:sample_demo/providers/favorites_provider.dart'; // NEW: Import
import 'package:sample_demo/screens/auth_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

// UPDATED COLOR PALETTE - Maroon & Complementary Colors
const Color kMaroon = Color(0xFF800020);
const Color kDarkMaroon = Color(0xFF5C0011);
const Color kRoseGold = Color(0xFFB76E79);
const Color kCream = Color(0xFFFFF8E7);
const Color kCharcoal = Color(0xFF2D2D2D);

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);

  final cartProvider = CartProvider();
  final favoritesProvider = FavoritesProvider(); // NEW: Create instance

  cartProvider.initializeAuthListener();
  favoritesProvider.initializeAuthListener(); // NEW: Initialize

  // NEW: Use MultiProvider to provide both
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider.value(value: favoritesProvider), // NEW
      ],
      child: const MyApp(),
    ),
  );

  FlutterNativeSplash.remove();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Collectibles & Memorabilia Store',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kMaroon,
          brightness: Brightness.light,
          primary: kMaroon,
          onPrimary: Colors.white,
          secondary: kRoseGold,
          onSecondary: Colors.white,
          background: kCream,
          surface: Colors.white,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: kCream,
        textTheme: GoogleFonts.latoTextTheme(
          Theme.of(context).textTheme.apply(
            bodyColor: kCharcoal,
            displayColor: kCharcoal,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kMaroon,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[400]!),
          ),
          labelStyle: TextStyle(color: kMaroon.withOpacity(0.8)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kMaroon, width: 2.0),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 1,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: kMaroon,
          foregroundColor: Colors.white,
          elevation: 2,
          centerTitle: true,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: kMaroon,
          foregroundColor: Colors.white,
        ),
        badgeTheme: const BadgeThemeData(
          backgroundColor: kDarkMaroon,
          textColor: Colors.white,
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}