import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_card.dart';
import '../services/purchase_service.dart';

class PremiumScreen extends StatefulWidget {
  final PurchaseService purchaseService;
  const PremiumScreen({super.key, required this.purchaseService});

  // TODO: Replace with your actual Store Product IDs
  static const String monthlySubscriptionId = 'premium_monthly_sub';
  static const String yearlySubscriptionId = 'premium_yearly_sub';

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  String _selectedProductId = PremiumScreen.monthlySubscriptionId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E1E2C), Color(0xFF0D0D12)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SizedBox(height: 10.h),
              const Icon(Icons.star_rounded, size: 80, color: Colors.amberAccent),
              SizedBox(height: 24.h),
              Center(
                child: Text(
                  'Go Premium',
                  style: GoogleFonts.outfit(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Center(
                child: Text(
                  'Unlock the full power of focus.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 16.sp,
                    color: Colors.white60,
                  ),
                ),
              ),
              SizedBox(height: 40.h),
              _buildBenefitRow(Icons.lock_rounded, 'Exclusive: Deep Focus Mode'),
              _buildBenefitRow(Icons.block_rounded, 'Zero Advertisements'),
              _buildBenefitRow(Icons.insights_rounded, 'Advanced Usage Analytics'),
              _buildBenefitRow(Icons.palette_rounded, 'Custom Background Themes'),
              _buildBenefitRow(Icons.support_agent_rounded, 'Priority Shield Support'),
              SizedBox(height: 48.h),
              _buildPriceCard(
                'Monthly Growth', 
                '\$2.99 / mo', 
                true,
                PremiumScreen.monthlySubscriptionId,
              ),
              SizedBox(height: 16.h),
              _buildPriceCard(
                'Annual Focus', 
                '\$24.99 / yr', 
                false,
                PremiumScreen.yearlySubscriptionId,
              ),
              SizedBox(height: 40.h),
              _buildSubscribeButton(context),
              SizedBox(height: 24.h),
              Center(
                child: TextButton(
                  onPressed: () => _handleRestore(context),
                  child: Text(
                    'Restore Purchases',
                    style: GoogleFonts.outfit(color: Colors.white30, fontSize: 12.sp),
                  ),
                ),
              ),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitRow(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(icon, color: Colors.greenAccent, size: 20.r),
          SizedBox(width: 15.w),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.outfit(fontSize: 14.sp, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard(String title, String price, bool isPopular, String productId) {
    final bool isSelected = _selectedProductId == productId;

    return GestureDetector(
      onTap: () => setState(() => _selectedProductId = productId),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF6C63FF) : Colors.transparent,
            width: 2,
          ),
        ),
        child: GlassCard(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          borderRadius: 16,
          gradientColors: isPopular 
              ? [const Color(0xFF6C63FF).withOpacity(0.15), const Color(0xFF6C63FF).withOpacity(0.05)] 
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isPopular)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        'MOST POPULAR',
                        style: GoogleFonts.outfit(fontSize: 8.sp, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  Text(
                    title,
                    style: GoogleFonts.outfit(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    price,
                    style: GoogleFonts.outfit(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                  SizedBox(width: 10.w),
                  Icon(
                    isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                    color: isSelected ? const Color(0xFF6C63FF) : Colors.white24,
                    size: 20.r,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubscribeButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56.h,
      child: ElevatedButton(
        onPressed: () => _handlePurchase(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C63FF),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          elevation: 0,
        ),
        child: Text(
          'Subscribe Now',
          style: GoogleFonts.outfit(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  void _handlePurchase(BuildContext context) async {
    await widget.purchaseService.buySubscription(_selectedProductId);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Processing purchase...')),
      );
      Navigator.pop(context);
    }
  }

  void _handleRestore(BuildContext context) async {
    await widget.purchaseService.restorePurchases();
  }
}
