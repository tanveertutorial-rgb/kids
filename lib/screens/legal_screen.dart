import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/playful_3d_card.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Container(
          color: const Color(0xFFFAF9F6), // Cream background
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                TabBar(
                  labelColor: const Color(0xFF58CC02),
                  unselectedLabelColor: const Color(0xFF777777),
                  indicatorColor: const Color(0xFF58CC02),
                  indicatorWeight: 4,
                  labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 16.sp),
                  tabs: const [
                    Tab(text: 'Privacy Policy'),
                    Tab(text: 'Terms of Service'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildPrivacyPolicy(),
                      _buildTermsOfService(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF3C3C3C), size: 24),
          ),
          SizedBox(width: 8.w),
          Text(
            'Legal & Compliance',
            style: GoogleFonts.outfit(
              fontSize: 22.sp,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF3C3C3C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyPolicy() {
    return ListView(
      padding: EdgeInsets.all(24.r),
      children: [
        _buildSectionCard(
          title: '1. Information We Collect 🔒',
          content: 'Focus Pulse values your family\'s privacy above all. We DO NOT collect, store, or transmit any personal data, active browsing histories, or application logs to external servers. All processing (including accessibility analysis for social media app detection) is conducted 100% locally on your child\'s device.',
        ),
        SizedBox(height: 16.h),
        _buildSectionCard(
          title: '2. Accessibility Service Usage 🛡️',
          content: 'Our application uses the Android AccessibilityService API to detect when restricted applications (e.g. YouTube, TikTok) are opened or bypass attempts are executed in Chrome/Firefox. The service is strictly used to trigger navigation-back events. No accessibility inputs or personal screens are recorded.',
        ),
        SizedBox(height: 16.h),
        _buildSectionCard(
          title: '3. Data Security 🔑',
          content: 'Because your configuration and blocking stats remain locally inside private storage (SharedPreferences), they are fully protected by native operating system sandboxing. Uninstalling the application completely erases all logs instantly.',
        ),
        SizedBox(height: 16.h),
        _buildSectionCard(
          title: '4. Contact & Compliance 📧',
          content: 'For questions regarding local sandboxing or system guard compatibility, contact support directly at support@focuspulse.com.',
        ),
      ],
    );
  }

  Widget _buildTermsOfService() {
    return ListView(
      padding: EdgeInsets.all(24.r),
      children: [
        _buildSectionCard(
          title: '1. Acceptable Use 🤝',
          content: 'By activating Focus Pulse Guard, you affirm that you are the parent or legal guardian of the device user and possess authority to implement local content blocking for device health.',
        ),
        SizedBox(height: 16.h),
        _buildSectionCard(
          title: '2. Disclaimer of Warranty ⚠️',
          content: 'Focus Pulse is provided "as is". While our bypass protection represents a leading standard for blocking browsers and social apps, compatibility depends on operating system updates and hardware permissions.',
        ),
        SizedBox(height: 16.h),
        _buildSectionCard(
          title: '3. Local Configuration 📱',
          content: 'All configuration resides locally on the device. Focus Pulse is not responsible for data reset caused by manual operating system formatting or app data cache cleaning.',
        ),
      ],
    );
  }

  Widget _buildSectionCard({required String title, required String content}) {
    return Playful3DCard(
      borderRadius: 20,
      backgroundColor: Colors.white,
      borderColor: const Color(0xFF3C3C3C),
      shadowColor: const Color(0xFFE5E5E5),
      padding: EdgeInsets.all(18.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 16.sp,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF3C3C3C),
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            content,
            style: GoogleFonts.outfit(
              fontSize: 13.sp,
              color: const Color(0xFF777777),
              height: 1.4,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
