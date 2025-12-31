import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chat/screens/order_tracking_screen.dart';
import 'package:chat/screens/permission_screen.dart';
import 'package:chat/screens/userinfo_screen.dart';
import 'package:chat/screens/settings_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:chat/screens/details_screen.dart';
import 'package:chat/screens/login_screen.dart';
import 'package:chat/screens/cart_screen.dart';
import 'package:chat/screens/home_screen.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? false;
  final languageCode = prefs.getString('languageCode') ?? 'ar';

  runApp(MyApp(
    isDarkMode: isDarkMode,
    languageCode: languageCode,
    sharedPrefs: prefs,
  ));
}

class MyApp extends StatefulWidget {
  final bool isDarkMode;
  final String languageCode;
  final SharedPreferences sharedPrefs;

  const MyApp({
    super.key,
    required this.isDarkMode,
    required this.languageCode,
    required this.sharedPrefs,
  });

  @override
  // ignore: library_private_types_in_public_api
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool isDarkMode;
  late String languageCode;

  @override
  void initState() {
    super.initState();
    isDarkMode = widget.isDarkMode;
    languageCode = widget.languageCode;
  }

  void _toggleTheme(bool value) {
    setState(() {
      isDarkMode = value;
      widget.sharedPrefs.setBool('isDarkMode', value);
    });
  }

  void _changeLanguage(String langCode) {
    setState(() {
      languageCode = langCode;
      widget.sharedPrefs.setString('languageCode', langCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopping App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', ''), // دعم اللغة العربية فقط
        Locale('en', ''), // يمكنك إضافة الإنجليزية إذا أردت
      ],
      locale: Locale(languageCode),
      // إضافة التعديل للاتجاه من اليمين لليسار
      builder: (context, child) {
        return Directionality(
          textDirection:
              languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      initialRoute: '/',
      routes: {
        '/': (context) => LoginScreen(
              onThemeToggle: _toggleTheme,
              onLanguageChange: _changeLanguage,
            ),
        '/userInfo': (context) => const UserInfoScreen(),
        '/permission': (context) => const PermissionScreen(),
        '/home': (context) => HomeScreen(
              onThemeToggle: _toggleTheme,
              firstName: 'User',
              onLanguageChange: _changeLanguage,
            ),
        '/details': (context) => DetailsScreen(
            category: 'Category', images: const [], onAddToCart: (product) {}),
        '/cart': (context) => const CartScreen(cartItems: []),
        '/settings': (context) => SettingsScreen(
              isDarkMode: isDarkMode,
              onThemeToggle: _toggleTheme,
              onLanguageChange: _changeLanguage,
            ),
        '/orderTracking': (context) => const OrderTrackingScreen(),
      },
    );
  }
}
