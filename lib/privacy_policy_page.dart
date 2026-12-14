import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_language.dart';

class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  static const String _contactEmail = 'tauhidulislam252@gmail.com';

  Future<void> _copyEmail(bool isBangla) async {
    await Clipboard.setData(const ClipboardData(text: _contactEmail));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isBangla
              ? 'ইমেইল কপি করা হয়েছে: $_contactEmail'
              : 'Email copied: $_contactEmail',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: ValueListenableBuilder<bool>(
        valueListenable: appLanguageBangla,
        builder: (context, isBangla, _) {
          return Scaffold(
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE0F7FA), Color(0xFFF3E5F5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 16,
                      ),
                      child: Row(
                        children: [
                          Semantics(
                            button: true,
                            label: isBangla ? 'পেছনে যান' : 'Back',
                            child: Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              elevation: 2,
                              shadowColor: Colors.black26,
                              child: InkWell(
                                key: const ValueKey('privacy_back_button'),
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => Navigator.pop(context),
                                child: const SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: Color(0xFF5A189A),
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isBangla ? 'প্রাইভেসি পলিসি' : 'Privacy Policy',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF5A189A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: isBangla
                                ? _buildBanglaContent()
                                : _buildEnglishContent(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBanglaContent() {
    return Column(
      children: [
        _buildBanner(
          title: 'প্রাইভেসি পলিসি — Horof',
          subtitle: 'সর্বশেষ আপডেট: ১৪ ডিসেম্বর ২০২৬',
        ),
        const SizedBox(height: 16),
        _buildSection(
          icon: Icons.info_outline_rounded,
          iconColor: const Color(0xFF118AB2),
          title: '১. পরিচিতি',
          content:
              'Horof (প্যাকেজ: com.tauhidul.horof) ডেভেলপার তৌহিদুল ইসলাম কর্তৃক পরিচালিত একটি শিশু শিক্ষামূলক আরবি বর্ণমালা শেখার অ্যাপ। এটি সম্পূর্ণ অফলাইন, বিজ্ঞাপনমুক্ত এবং শিশুদের জন্য নিরাপদ।',
        ),
        const SizedBox(height: 12),
        _buildSection(
          icon: Icons.storage_rounded,
          iconColor: const Color(0xFF06D6A0),
          title: '২. তথ্য সংগ্রহ ও অফলাইন ব্যবহার',
          content:
              'Horof কোনো ব্যক্তিগত বা ডিভাইস তথ্য সংগ্রহ, সংরক্ষণ বা শেয়ার করে না।\n\n'
              '• কোনো নাম, ইমেইল, লোকেশন, ফাইল বা ডিভাইস আইডি সংগ্রহ করা হয় না\n'
              '• কোনো অ্যানালিটিক্স, কুকিজ, ট্র্যাকিং SDK বা Advertising ID (AD_ID) নেই\n'
              '• রিলিজ অ্যাপে ইন্টারনেট পারমিশন (INTERNET) ও ক্লাউড ব্যাকআপ (allowBackup=false) নেই\n'
              '• ভাষা নির্বাচন শুধু সেশন চলাকালে ডিভাইস মেমোরিতে থাকে এবং অডিও অফলাইনেই চলে',
        ),
        const SizedBox(height: 12),
        _buildSection(
          icon: Icons.child_friendly_rounded,
          iconColor: const Color(0xFFEF476F),
          title: '৩. শিশুদের গোপনীয়তা (COPPA ও Families Policy)',
          content:
              'এই অ্যাপ COPPA, GDPR-K এবং Google Play Families Policy অনুসরণ করে।\n\n'
              '• কোনো অ্যাকাউন্ট/লগইন, চ্যাট, বিজ্ঞাপন বা ইন-অ্যাপ কেনাকাটা নেই\n'
              '• Google Play Store-এ রেটিং দেওয়ার বাহ্যিক লিঙ্কটি অভিভাবক যাচাইকরণ (Parental Gate) দ্বারা সুরক্ষিত',
        ),
        const SizedBox(height: 12),
        _buildSection(
          icon: Icons.share_rounded,
          iconColor: const Color(0xFF4ECDC4),
          title: '৪. তৃতীয় পক্ষ ও পলিসি পরিবর্তন',
          content:
              'কোনো তথ্য তৃতীয় পক্ষের সাথে শেয়ার বা বিক্রি করা হয় না। কেবল অভিভাবক Parental Gate সমাধান করে Google Play Store-এ গেলে Google-এর নিজস্ব প্রাইভেসি পলিসি প্রযোজ্য হয়।\n\n'
              'পলিসিতে কোনো পরিবর্তন হলে এই পেজের তারিখ হালনাগাদ করা হবে।',
        ),
        const SizedBox(height: 12),
        _buildSection(
          icon: Icons.contact_mail_rounded,
          iconColor: const Color(0xFF9D4EDD),
          title: '৫. যোগাযোগ',
          content:
              'গোপনীয়তা সংক্রান্ত যেকোনো প্রশ্ন বা অনুরোধের জন্য যোগাযোগ করুন:\n\n'
              'ডেভেলপার: তৌহিদুল ইসলাম\n'
              'ইমেইল: $_contactEmail',
          trailing: _buildCopyEmailButton(isBangla: true),
        ),
        const SizedBox(height: 16),
        _buildSafetyBadge(isBangla: true),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildEnglishContent() {
    return Column(
      children: [
        _buildBanner(
          title: 'Privacy Policy — Horof',
          subtitle: 'Last Updated: December 14, 2026',
        ),
        const SizedBox(height: 16),
        _buildSection(
          icon: Icons.info_outline_rounded,
          iconColor: const Color(0xFF118AB2),
          title: '1. Introduction',
          content:
              'Horof (Package: com.tauhidul.horof) is a children\'s Arabic alphabet learning app developed by Tauhidul Islam in Bangladesh. It is 100% offline, ad-free, and safe for children.',
        ),
        const SizedBox(height: 12),
        _buildSection(
          icon: Icons.storage_rounded,
          iconColor: const Color(0xFF06D6A0),
          title: '2. Data Collection & Offline Operation',
          content:
              'Horof does NOT collect, store, or share any personal or device data.\n\n'
              '• No names, emails, location, files, or device identifiers are collected\n'
              '• No analytics, cookies, tracking SDKs, or Advertising ID (AD_ID)\n'
              '• Release builds have no INTERNET permission and no cloud backup (allowBackup=false)\n'
              '• Language selection stays in session memory only, and all audio plays locally',
        ),
        const SizedBox(height: 12),
        _buildSection(
          icon: Icons.child_friendly_rounded,
          iconColor: const Color(0xFFEF476F),
          title: '3. Children\'s Privacy (COPPA & Families Policy)',
          content:
              'Horof complies with COPPA, GDPR-K, and Google Play\'s Families Policy.\n\n'
              '• No login, chat, advertisements, or in-app purchases\n'
              '• The external link to rate Horof on Google Play is strictly protected by a Parental Gate',
        ),
        const SizedBox(height: 12),
        _buildSection(
          icon: Icons.share_rounded,
          iconColor: const Color(0xFF4ECDC4),
          title: '4. Third-Party Links & Policy Updates',
          content:
              'We do not sell or share data with third parties. If an adult completes the Parental Gate to open Google Play Store, Google\'s Privacy Policy applies.\n\n'
              'Any future updates to this policy will be reflected by the "Last Updated" date above.',
        ),
        const SizedBox(height: 12),
        _buildSection(
          icon: Icons.contact_mail_rounded,
          iconColor: const Color(0xFF9D4EDD),
          title: '5. Contact Us',
          content:
              'For any privacy questions or requests, please contact:\n\n'
              'Developer: Tauhidul Islam\n'
              'Email: $_contactEmail',
          trailing: _buildCopyEmailButton(isBangla: false),
        ),
        const SizedBox(height: 16),
        _buildSafetyBadge(isBangla: false),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildCopyEmailButton({required bool isBangla}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: OutlinedButton.icon(
        key: const ValueKey('privacy_copy_email_button'),
        onPressed: () => _copyEmail(isBangla),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF5A189A),
          side: const BorderSide(color: Color(0xFF5A189A)),
          minimumSize: const Size(140, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: const Icon(Icons.copy_rounded, size: 18),
        label: Text(
          isBangla ? 'ইমেইল কপি করুন' : 'Copy Email',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildBanner({required String title, required String subtitle}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5A189A), Color(0xFF9D4EDD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.shield_rounded, color: Colors.white, size: 52),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF222222),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF444444),
              height: 1.75,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  Widget _buildSafetyBadge({required bool isBangla}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF06D6A0).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF06D6A0).withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_rounded, color: Color(0xFF028090), size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isBangla
                  ? 'Horof ১০০% অফলাইন, বিজ্ঞাপনমুক্ত ও শিশুদের জন্য নিরাপদ।'
                  : 'Horof is 100% offline, ad-free, and safe for children.',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF028090),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
