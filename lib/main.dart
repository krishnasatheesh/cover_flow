import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app_theme.dart';
import 'models/product.dart';
import 'services/product_service.dart';
import 'screens/home_screen.dart';        // changed from products_tab.dart
import 'screens/calculator_tab.dart';
import 'firebase_options.dart';   // ADD at top with other imports

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await Hive.initFlutter();
  Hive.registerAdapter(ProductAdapter());

  try {
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Appa's Price Book",
      theme: AppTheme.theme,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentTab = 0;
  late ProductService _productService;
  bool _serviceReady = false;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    _productService = ProductService();
    await _productService.init();
    if (mounted) setState(() => _serviceReady = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentTab == 0 ? "📦 Price Book" : "🧮 Calculator",
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Icon(
              Icons.cloud_done_outlined,
              color: Colors.white.withOpacity(0.85),
              size: 26,
            ),
          ),
        ],
      ),
      body: _serviceReady
          ? IndexedStack(
              index: _currentTab,
              children: [
                HomeScreen(productService: _productService), // changed from ProductsTab
                const CalculatorTab(),
              ],
            )
          : const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppTheme.primary),
                  SizedBox(height: 18),
                  Text(
                    'Loading your products...',
                    style: TextStyle(fontSize: 18, color: AppTheme.textMid),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (i) => setState(() => _currentTab = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate_outlined),
            activeIcon: Icon(Icons.calculate),
            label: 'Calculator',
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _productService.dispose();
    super.dispose();
  }
}