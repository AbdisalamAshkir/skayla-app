import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

import 'screens/home_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/cart_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/bottom_nav.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'screens/saved_screen.dart';
import 'screens/admin/admin_login_screen.dart';
import 'providers/admin_provider.dart';

Future<void> main() async {
WidgetsFlutterBinding.ensureInitialized();

await Firebase.initializeApp(
options: DefaultFirebaseOptions.currentPlatform,
);

runApp(
  MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => CartProvider()),
      ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ChangeNotifierProvider(create: (_) => AdminAuthProvider()),
    ],
    child: const SkaylaApp(),
  ),
);
}

class SkaylaApp extends StatelessWidget {
const SkaylaApp({super.key});

@override
Widget build(BuildContext context) {
return MaterialApp(
debugShowCheckedModeBanner: false,
title: 'Skayla Shop',
theme: AppTheme.lightTheme,
home: const MainNavigationScreen(),
);
}
}

class MainNavigationScreen extends StatefulWidget {
const MainNavigationScreen({super.key});

@override
State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
int _selectedIndex = 0;

final List<Widget> _screens = [
const SkaylaHomePage(),
const SkaylaShopScreen(),
const CartScreen(),
const SavedScreen(),
const Center(child: Text('Profile')),
];

@override
Widget build(BuildContext context) {
return Scaffold(
body: SafeArea(
child: _screens[_selectedIndex],
),
bottomNavigationBar: SkaylaBottomNav(
currentIndex: _selectedIndex,
onTap: (index) {
setState(() {
_selectedIndex = index;
});
},
),
);
}
}
