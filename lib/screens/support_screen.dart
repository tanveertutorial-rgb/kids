import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_card.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0D0B14), Color(0xFF010002)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              children: [
                _buildHeader(context),
                SizedBox(height: 24.h),
                _buildVisionCard(),
                SizedBox(height: 24.h),
                _buildUsageGuide(),
                SizedBox(height: 24.h),
                _buildContactCard(),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        ),
        SizedBox(width: 8.w),
        Text(
          'Support & Vision',
          style: GoogleFonts.outfit(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildVisionCard() {
    return GlassCard(
      borderRadius: 28,
      padding: EdgeInsets.all(24.r),
      gradientColors: [Colors.purpleAccent.withOpacity(0.1), Colors.purpleAccent.withOpacity(0.02)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: Colors.purpleAccent),
              SizedBox(width: 12.w),
              Text(
                'Our Mission',
                style: GoogleFonts.outfit(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            'Focus Pulse was created with a singular vision: to protect the most vulnerable from digital addiction. Our technology targets addictive short-form content to reclaim time for what matters most.',
            style: GoogleFonts.outfit(fontSize: 14.sp, color: Colors.white70, height: 1.5),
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
          const Icon(Icons.check_circle_outline_rounded, color: Colors.purpleAccent, size: 20),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.outfit(fontSize: 12.sp, color: Colors.white54),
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
          style: GoogleFonts.outfit(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        SizedBox(height: 16.h),
        _guideStep('1', 'Enable Permissions', 'Focus Pulse requires Accessibility Permissions to detect and skip distractions.'),
        _guideStep('2', 'Configure Shields', 'Select which platforms you want to shield (YouTube, TikTok, etc.) under Shield Configuration.'),
        _guideStep('3', 'Set Block Delay', 'Use "Intelligent Intervention" to set a grace period before the app closes.'),
        _guideStep('4', 'Use Curious Mode', 'Need a break? Start "Curious Mode" for a conscious, timed focus session.'),
      ],
    );
  }

  Widget _guideStep(String number, String title, String description) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: GlassCard(
        borderRadius: 20,
        padding: EdgeInsets.all(16.r),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28.r,
              height: 28.r,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white10),
              alignment: Alignment.center,
              child: Text(number, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white54)),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.outfit(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(height: 4.h),
                  Text(description, style: GoogleFonts.outfit(fontSize: 13.sp, color: Colors.white60)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard() {
    return GlassCard(
      borderRadius: 28,
      padding: EdgeInsets.all(24.r),
      gradientColors: [Colors.blueAccent.withOpacity(0.1), Colors.blueAccent.withOpacity(0.02)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Need Help?',
            style: GoogleFonts.outfit(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          SizedBox(height: 8.h),
          Text(
            'Have ideas or issues? We are here to help you stay focused.',
            style: GoogleFonts.outfit(fontSize: 14.sp, color: Colors.white70),
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {}, // Email launcher can be added here
              icon: const Icon(Icons.mail_outline_rounded),
              label: const Text('Contact Support'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                padding: EdgeInsets.symmetric(vertical: 14.h),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Center(
            child: Text(
              'Version 1.2.0 (Build 302)',
              style: GoogleFonts.outfit(fontSize: 11.sp, color: Colors.white24),
            ),
          ),
        ],
      ),
    );
  }
}
