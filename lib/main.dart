import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../../core/core.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);
  await dotenv.load();

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  bool _isLoading = true;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_initialized && mounted) {
        _initialized = true;
        _loadUser();
      }
    });
  }

  Future<void> _loadUser() async {
    if (!mounted) return;
    
    try {
      await ref.read(signInControllerProvider.notifier).loadUser();
    } catch (e) {
      logger.e("Error loading user: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final authState = ref.watch(signInControllerProvider);

    // Show loading while initializing
    if (_isLoading && authState.isLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppStrings.appName,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        // ✅ Add routes here
        initialRoute: AppRoutes.welcome,
        routes: AppRoutes.routes,
        onGenerateRoute: (settings) {
          // Handle dynamic routes if needed
          return null;
        },
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      // ✅ Add routes here
      initialRoute: AppRoutes.welcome,
      routes: AppRoutes.routes,
      onGenerateRoute: (settings) {
        // Handle dynamic routes with parameters if needed
        // Example:
        // if (settings.name == '/product-details') {
        //   final productId = settings.arguments as String;
        //   return MaterialPageRoute(
        //     builder: (context) => ProductDetailsScreen(productId: productId),
        //   );
        // }
        return null;
      },
      // Remove this if you want to use routes only
      // home: const MainScreenUser(),
    );
  }
}