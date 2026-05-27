import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/playful_3d_card.dart';
import '../widgets/playful_3d_button.dart';
import '../services/purchase_service.dart';
import 'legal_screen.dart';


class PremiumScreen extends StatefulWidget {
  final PurchaseService purchaseService;
  const PremiumScreen({super.key, required this.purchaseService});

  static const String monthlySubscriptionId = 'premium_monthly_sub';
  static const String yearlySubscriptionId = 'premium_yearly_sub';
  static const String lifetimeSubscriptionId = 'premium_lifetime_sub';

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  String _selectedProductId = PremiumScreen.yearlySubscriptionId; // Default to best value!

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFFFAF9F6), // Soft Cream background
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
            children: [
              // Navigation close button
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF3C3C3C), size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              
              // 3D Crown / Mascot Header
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 90.r,
                      height: 90.r,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF2CC),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF3C3C3C), width: 2),
                      ),
                    ),
                    Text(
                      '👑', // Royal premium emoji
                      style: TextStyle(fontSize: 54.sp),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              Center(
                child: Text(
                  'Go Plus',
                  style: GoogleFonts.outfit(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF3C3C3C),
                  ),
                ),
              ),
              Center(
                child: Text(
                  'Unlock the ultimate digital protection',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 15.sp,
                    color: const Color(0xFF777777),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 24.h),

              // Customer Testimonial Speech Bubble
              _buildParentTestimonial(),

              SizedBox(height: 24.h),

              // Premium Benefits
              _buildBenefitRow(Icons.lock_rounded, 'Parental Settings Lock', 'Solve math challenges to edit settings'),
              _buildBenefitRow(Icons.timer_rounded, 'Temporary Break Power', 'Give short, timed app breaks automatically'),
              _buildBenefitRow(Icons.block_rounded, '100% Ad-Free Experience', 'Zero promotional distractions'),
              _buildBenefitRow(Icons.insights_rounded, 'Detailed Protection History', 'Advanced weekly usage charts & insights'),
              _buildBenefitRow(Icons.support_agent_rounded, 'Priority Support', 'Direct channel to our support team'),

              SizedBox(height: 28.h),

              // Pricing Tiers
              _buildPriceCard(
                title: 'Monthly Focus',
                price: '\$2.99 / mo',
                subtext: 'Billed monthly',
                isPopular: false,
                isBestSavings: false,
                productId: PremiumScreen.monthlySubscriptionId,
              ),
              SizedBox(height: 12.h),
              _buildPriceCard(
                title: 'Annual Protection',
                price: '\$19.99 / yr',
                subtext: 'Just \$1.66/mo (billed annually)',
                isPopular: true,
                isBestSavings: true,
                productId: PremiumScreen.yearlySubscriptionId,
              ),
              SizedBox(height: 12.h),
              _buildPriceCard(
                title: 'Lifetime Guard',
                price: '\$49.99',
                subtext: 'One-time payment. Forever protected.',
                isPopular: false,
                isBestSavings: false,
                productId: PremiumScreen.lifetimeSubscriptionId,
              ),

              SizedBox(height: 28.h),

              // Risk Reversal Subscribe Button
              _buildSubscribeButton(context),
              
              SizedBox(height: 12.h),
              Center(
                child: Text(
                  '🛡️ Try completely risk-free. Cancel anytime in 1-tap.',
                  style: GoogleFonts.outfit(
                    color: const Color(0xFF777777),
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 16.h),
              Center(
                child: TextButton(
                  onPressed: () => _handleRestore(context),
                  child: Text(
                    'Restore Purchases',
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF777777),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              // Playstore Legal Policy Compliance Links
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LegalScreen()),
                    ),
                    child: Text(
                      'Terms of Use',
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF999999),
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  Text(
                    ' • ',
                    style: TextStyle(color: const Color(0xFF999999), fontSize: 11.sp),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LegalScreen()),
                    ),
                    child: Text(
                      'Privacy Policy',
                      style: GoogleFonts.outfit(
                        color: const Color(0xFF999999),
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParentTestimonial() {
    return Playful3DCard(
      borderRadius: 18,
      backgroundColor: const Color(0xFFFFF9E6), // Warm yellow speech bubble background
      borderColor: const Color(0xFFFFC000),
      shadowColor: const Color(0xFFE0A000),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          // Security Owl mascot avatar circle
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF3C3C3C), width: 1.5),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/owl_mascot_3d.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"Focus Pulse completely saved our family’s dinner times!"',
                  style: GoogleFonts.outfit(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    color: const Color(0xFF3C3C3C),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '— Sarah M., Mom of 2',
                  style: GoogleFonts.outfit(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF777777),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitRow(IconData icon, String title, String description) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(4.r),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF7E3),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF58CC02), width: 1.5),
            ),
            child: Icon(icon, color: const Color(0xFF58CC02), size: 16.r),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 14.sp,
                    color: const Color(0xFF3C3C3C),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  description,
                  style: GoogleFonts.outfit(
                    fontSize: 12.sp,
                    color: const Color(0xFF777777),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard({
    required String title,
    required String price,
    required String subtext,
    required bool isPopular,
    required bool isBestSavings,
    required String productId,
  }) {
    final bool isSelected = _selectedProductId == productId;

    return GestureDetector(
      onTap: () => setState(() => _selectedProductId = productId),
      child: Playful3DCard(
        borderRadius: 18,
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
        margin: const EdgeInsets.only(bottom: 4),
        borderWidth: 2,
        shadowDepth: isSelected ? 4 : 2,
        backgroundColor: Colors.white,
        borderColor: isSelected ? const Color(0xFF58CC02) : const Color(0xFFCCCCCC),
        shadowColor: isSelected ? const Color(0xFF3C8B01) : const Color(0xFFE5E5E5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isBestSavings) ...[
                    Container(
                      margin: EdgeInsets.only(bottom: 4.h),
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF9800), // Playful Orange badge
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(color: const Color(0xFF3C3C3C), width: 1),
                      ),
                      child: Text(
                        'SAVE 45% 🔥',
                        style: GoogleFonts.outfit(
                          fontSize: 8.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF3C3C3C),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtext,
                    style: GoogleFonts.outfit(
                      fontSize: 12.sp,
                      color: const Color(0xFF777777),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Text(
                  price,
                  style: GoogleFonts.outfit(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF3C3C3C),
                  ),
                ),
                SizedBox(width: 12.w),
                Icon(
                  isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: isSelected ? const Color(0xFF58CC02) : const Color(0xFFCCCCCC),
                  size: 24.r,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscribeButton(BuildContext context) {
    // Show trial text if Annual/Monthly selected, or standard purchase if Lifetime selected
    final bool isLifetime = _selectedProductId == PremiumScreen.lifetimeSubscriptionId;
    final String label = isLifetime ? 'GET LIFETIME SHIELD 🛡️' : 'START 7-DAY FREE TRIAL 🚀';

    return Playful3DButton(
      onPressed: () => _handlePurchase(context),
      backgroundColor: const Color(0xFF58CC02),
      shadowColor: const Color(0xFF3C8B01),
      height: 54.h,
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.outfit(
          fontSize: 16.sp,
          fontWeight: FontWeight.w900,
          color: Colors.white,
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
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Restoring previous purchases...')),
      );
    }
  }
}
