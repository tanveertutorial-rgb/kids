import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/playful_3d_card.dart';
import '../widgets/playful_3d_button.dart';
import 'legal_screen.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFFFAF9F6), // Soft Cream background
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            children: [
              _buildHeader(context),
              SizedBox(height: 24.h),
              _buildVisionCard(),
              SizedBox(height: 24.h),
              _buildUsageGuide(),
              SizedBox(height: 24.h),
              _buildShareCard(context),
              SizedBox(height: 24.h),
              _buildContactCard(context),
              SizedBox(height: 40.h),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF3C3C3C), size: 24),
        ),
        SizedBox(width: 8.w),
        Text(
          'Support & Vision',
          style: GoogleFonts.outfit(
            fontSize: 24.sp,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF3C3C3C),
          ),
        ),
      ],
    );
  }

  Widget _buildVisionCard() {
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(24.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFF9800), size: 26),
              SizedBox(width: 12.w),
              Text(
                'Our Mission 🚀',
                style: GoogleFonts.outfit(
                  fontSize: 18.sp, 
                  fontWeight: FontWeight.w900, 
                  color: const Color(0xFF3C3C3C),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            'Focus Pulse was created with a singular vision: to protect the most vulnerable from digital addiction. Our technology targets addictive short-form content to reclaim time for what matters most.',
            style: GoogleFonts.outfit(
              fontSize: 14.sp, 
              color: const Color(0xFF777777), 
              height: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12.h),
          _visionBenefit('Protecting Kids', 'Shielding young minds from dopamine loops.'),
          _visionBenefit('Assisting Elders', 'Simplifying the digital experience for safety.'),
          _visionBenefit('Boosting Productivity', 'Replacing scrolling with meaningful focus.'),
        ],
      ),
    );
  }

  Widget _visionBenefit(String title, String subtitle) {
    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF58CC02), size: 22),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 14.sp, 
                    fontWeight: FontWeight.w900, 
                    color: const Color(0xFF3C3C3C),
                  ),
                ),
                Text(
                  subtitle,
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

  Widget _buildUsageGuide() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How to Use',
          style: GoogleFonts.outfit(
            fontSize: 20.sp, 
            fontWeight: FontWeight.w900, 
            color: const Color(0xFF3C3C3C),
          ),
        ),
        SizedBox(height: 16.h),
        _guideStep('1', 'Enable Permissions', 'Focus Pulse needs System Guard Permission to detect and navigate away from blocked social media apps.'),
        _guideStep('2', 'Choose Apps to Block', 'Select which platforms you want to shield (YouTube, TikTok, etc.) under the blocking grid.'),
        _guideStep('3', 'Use Shield Timer', 'Use Shield Timer to set how many seconds your child gets to say goodbye before the app closes.'),
        _guideStep('4', 'Use Timed Breaks', 'Need a break? Use Temporary Break to let your child use social media for a short, timed session.'),
      ],
    );
  }

  Widget _guideStep(String number, String title, String description) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Playful3DCard(
        borderRadius: 20,
        backgroundColor: Colors.white,
        borderColor: const Color(0xFF3C3C3C),
        shadowColor: const Color(0xFFE5E5E5),
        padding: EdgeInsets.all(16.r),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32.r,
              height: 32.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle, 
                color: const Color(0xFFEBF7E3),
                border: Border.all(color: const Color(0xFF58CC02), width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                number, 
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w900, 
                  color: const Color(0xFF3B8A02),
                  fontSize: 14.sp,
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title, 
                    style: GoogleFonts.outfit(
                      fontSize: 15.sp, 
                      fontWeight: FontWeight.w900, 
                      color: const Color(0xFF3C3C3C),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description, 
                    style: GoogleFonts.outfit(
                      fontSize: 13.sp, 
                      color: const Color(0xFF777777),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareCard(BuildContext context) {
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: const Color(0xFFFFF3E0), // Warm golden light background
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE0A000),
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.share_rounded, color: Color(0xFFFF9800), size: 24),
              SizedBox(width: 10.w),
              Text(
                'Help Other Parents 👨‍👩‍👧‍👦',
                style: GoogleFonts.outfit(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF3C3C3C),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'Know another parent struggling with screen-time battles? Share Focus Pulse and help them reclaim family time!',
            style: GoogleFonts.outfit(
              fontSize: 12.sp,
              color: const Color(0xFF777777),
              height: 1.4,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16.h),
          Playful3DButton(
            onPressed: () {
              Clipboard.setData(const ClipboardData(
                text: 'Hey! Check out Focus Pulse. It\'s an amazing new parental app that blocks YouTube Shorts and TikTok addictiveness instantly. Download it here: https://focuspulse.com',
              ));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('📲 Recommendation copied to clipboard! Share it with your friends!'),
                  backgroundColor: Color(0xFFFF9800),
                ),
              );
            },
            backgroundColor: const Color(0xFFFF9800),
            shadowColor: const Color(0xFFE65100),
            height: 44.h,
            child: Text(
              'SHARE WITH PARENTS 🎁',
              style: GoogleFonts.outfit(
                fontSize: 13.sp,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(BuildContext context) {
    return Playful3DCard(
      borderRadius: 24,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(24.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Need Help? 👋',
            style: GoogleFonts.outfit(
              fontSize: 18.sp, 
              fontWeight: FontWeight.w900, 
              color: const Color(0xFF3C3C3C),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Have ideas or issues? We are here to help you stay focused.',
            style: GoogleFonts.outfit(
              fontSize: 14.sp, 
              color: const Color(0xFF777777),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 20.h),
          Playful3DButton(
            onPressed: () {},
            backgroundColor: const Color(0xFF0288D1),
            shadowColor: const Color(0xFF01579B),
            height: 50.h,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.mail_outline_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8.w),
                Text(
                  'CONTACT SUPPORT',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          const Divider(color: Color(0xFFE5E5E5), thickness: 2),
          SizedBox(height: 10.h),
          // Legal Compliance Section (Playstore Requirement)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LegalScreen()),
                ),
                child: Text(
                  'Privacy Policy & Terms',
                  style: GoogleFonts.outfit(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF58CC02),
                  ),
                ),
              ),
              Text(
                'v1.2.0 (Build 302)',
                style: GoogleFonts.outfit(
                  fontSize: 11.sp, 
                  color: const Color(0xFF999999),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

}
