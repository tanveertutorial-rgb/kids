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
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFFAF9F6),
            primaryColor: const Color(0xFF58CC02),
            useMaterial3: true,
            textTheme: GoogleFonts.outfitTextTheme(
              ThemeData.light().textTheme.copyWith(
                titleLarge: const TextStyle(color: Color(0xFF3C3C3C), fontWeight: FontWeight.bold),
                bodyLarge: const TextStyle(color: Color(0xFF777777)),
                bodyMedium: const TextStyle(color: Color(0xFF777777)),
              ),
            ),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF58CC02),
              brightness: Brightness.light,
              primary: const Color(0xFF58CC02),
            ),
          ),
          home: HomeScreen(purchaseService: purchaseService),
        );
      },
    );
  }
}
