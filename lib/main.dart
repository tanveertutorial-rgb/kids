import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/ad_service.dart';
import 'services/purchase_service.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  final purchaseService = PurchaseService();
  
  // Safe, non-blocking initialization of third-party services
  _initializeServices(purchaseService);
  
  runApp(ShortsBlockerApp(purchaseService: purchaseService));
}

Future<void> _initializeServices(PurchaseService purchaseService) async {
  try {
    await Future.wait([
      AdService.initialize(),
      purchaseService.initialize(),
    ]);
  } catch (e) {
    debugPrint('Service initialization failed: $e');
  }
}

class ShortsBlockerApp extends StatelessWidget {
  final PurchaseService purchaseService;
  const ShortsBlockerApp({super.key, required this.purchaseService});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Focus Pulse',
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0D0D12),
            primaryColor: const Color(0xFF6C63FF),
            useMaterial3: true,
            textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6C63FF),
              brightness: Brightness.dark,
            ),
          ),
          home: HomeScreen(purchaseService: purchaseService),
        );
      },
    );
  }
}
