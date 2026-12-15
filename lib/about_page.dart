import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'alphabet_data.dart';
import 'app_language.dart';
import 'app_theme.dart';

/// Displays offline app details, feature list, developer contact, and version info.
class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  static const String _contactEmail = 'tauhidulislam252@gmail.com';
  String _version = '1.0.0';

  // -------------------------------------------------------------------------
  // Lifecycle, Version Loading & Clipboard Helpers
  // -------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    if (kIsWeb) return;
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) setState(() => _version = info.version);
    } catch (_) {}
  }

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

  String _formattedLetterList({required bool isBangla}) {
    return arabicAlphabetList
        .map(
          (letter) =>
              '${letter.arabic} (${letter.pronunciation(isBangla: isBangla)})',
        )
        .join(' • ');
  }

  // -------------------------------------------------------------------------
  // Main Scaffold & Top Navigation Bar
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: HorofTheme.systemUiStyle,
      child: ValueListenableBuilder<bool>(
        valueListenable: appLanguageBangla,
        builder: (context, isBangla, _) {
          return Scaffold(
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: HorofTheme.scaffoldGradient,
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
                              shadowColor:
                                  HorofTheme.primaryBlue.withValues(alpha: 0.2),
                              child: InkWell(
                                key: const ValueKey('about_back_button'),
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => Navigator.pop(context),
                                child: const SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: HorofTheme.primaryBlue,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isBangla ? 'অ্যাপ সম্পর্কে' : 'About App',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: HorofTheme.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: Column(
                              children: [
                                if (isBangla)
                                  _buildBanglaContent()
                                else
                                  _buildEnglishContent(),
                                HorofCopyrightFooter(
                                  key: const ValueKey('about_copyright_text'),
                                  isBangla: isBangla,
                                  padding: const EdgeInsets.only(bottom: 8),
                                ),
                              ],
                            ),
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

  // -------------------------------------------------------------------------
  // Localized Body Content (Bangla & English)
  // -------------------------------------------------------------------------

  Widget _buildBanglaContent() {
    return Column(
      children: [
        _buildHeroCard(isBangla: true),
        const SizedBox(height: 16),
        _buildInfoCard(
          icon: Icons.auto_awesome_rounded,
          iconColor: HorofTheme.sunnyGold,
          title: 'অ্যাপ সম্পর্কে',
          content:
              'Horof হলো শিশুদের জন্য তৈরি একটি বিশেষ আরবি বর্ণমালা শিক্ষার অ্যাপ। এই অ্যাপটির মাধ্যমে শিশুরা মজাদার রঙিন কার্ড এবং অডিও উচ্চারণের সাহায্যে সহজেই আরবি হরফগুলো শিখতে পারে। প্রতিটি হরফের সাথে বাংলা ও ইংরেজি উচ্চারণ দেওয়া আছে।',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.stars_rounded,
          iconColor: const Color(0xFFFF9233),
          title: 'মূল বৈশিষ্ট্যসমূহ',
          content:
              '✅ সম্পূর্ণ ৩০টি আরবি হরফ একসাথে\n'
              '✅ প্রতিটি হরফের বাংলা ও ইংরেজি উচ্চারণ\n'
              '✅ স্পষ্ট ও শুদ্ধ অডিও উচ্চারণ\n'
              '✅ রঙিন ও আকর্ষণীয় 3D কার্ড ডিজাইন\n'
              '✅ কার্ড চাপলে অডিও বাজে\n'
              '✅ সম্পূর্ণ ইন্টারনেট ছাড়াই কাজ করে\n'
              '✅ কোনো বিজ্ঞাপন নেই, সম্পূর্ণ বিনামূল্যে\n'
              '✅ শিশুবান্ধব সহজ ইন্টারফেস\n'
              '✅ ডান থেকে বামে আরবি বিন্যাস (RTL)',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.school_rounded,
          iconColor: HorofTheme.skyBlue,
          title: 'কেন Horof ব্যবহার করবেন?',
          content:
              '📌 সঠিক আরবি উচ্চারণ: প্রতিটি হরফের জন্য আলাদা অডিও রেকর্ডিং রয়েছে যা শিশুদের সঠিক উচ্চারণ শিখতে সাহায্য করে।\n\n'
              '📌 আকর্ষণীয় ডিজাইন: রঙিন 3D কার্ড শিশুদের মনোযোগ ধরে রাখে এবং শেখাকে আনন্দময় করে তোলে।\n\n'
              '📌 অফলাইন ব্যবহার: একবার ডাউনলোড করলেই সবসময় ব্যবহার করা যাবে, ইন্টারনেটের প্রয়োজন নেই।\n\n'
              '📌 নিরাপদ ও পরিষ্কার: কোনো বিজ্ঞাপন, ট্র্যাকিং বা পপ-আপ নেই — শুধুমাত্র চাইলে মেনু থেকে প্লে স্টোরে রেটিং দেওয়া যায়।',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.menu_book_rounded,
          iconColor: HorofTheme.mintTeal,
          title: 'আরবি হরফের তালিকা',
          content:
              'এই অ্যাপে মোট ৩০টি আরবি হরফ রয়েছে:\n\n'
              '${_formattedLetterList(isBangla: true)}',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.person_rounded,
          iconColor: const Color(0xFF2ECC8B),
          title: 'ডেভেলপার ও যোগাযোগ',
          content:
              '👨‍💻 ডেভেলপার: তৌহিদুল ইসলাম\n'
              '📧 ইমেইল: $_contactEmail\n'
              '🌍 দেশ: বাংলাদেশ\n'
              '📱 অ্যাপের ধরন: শিশু শিক্ষামূলক\n'
              '🗓️ প্রকাশের বছর: ২০২৬\n\n'
              'এই অ্যাপটি শিশুদের কুরআন পড়ার প্রস্তুতি হিসেবে আরবি বর্ণমালা শেখার সুযোগ দেওয়ার লক্ষ্যে তৈরি করা হয়েছে।',
          trailing: _buildCopyEmailButton(isBangla: true),
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.child_care_rounded,
          iconColor: HorofTheme.coralPink,
          title: 'বয়সসীমা ও নিরাপত্তা',
          content:
              '👶 উপযুক্ত বয়স: ৩ বছর ও তার উপরে\n'
              '🔞 কন্টেন্ট রেটিং: সকলের জন্য (Everyone)\n'
              '🛡️ শিশু নিরাপত্তা: COPPA ও Google Play Families নীতিমালা অনুসরণ করে\n'
              '📵 ডেটা সংগ্রহ: কোনো ব্যক্তিগত তথ্য সংগ্রহ হয় না\n'
              '🚫 বিজ্ঞাপন: কোনো বিজ্ঞাপন বা ইন-অ্যাপ কেনাকাটা নেই\n'
              '💰 মূল্য: সম্পূর্ণ বিনামূল্যে',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.update_rounded,
          iconColor: HorofTheme.mintTeal,
          title: 'ভার্সন তথ্য',
          content:
              '📱 বর্তমান ভার্সন: $_version\n'
              '🤖 সমর্থিত ডিভাইস: Android 7.0 বা তার উপরে',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.favorite_rounded,
          iconColor: HorofTheme.coralPink,
          title: 'আমাদের অনুপ্রেরণা',
          content:
              'প্রতিটি মুসলিম শিশুর স্বপ্ন হলো কুরআন পড়তে শেখা। কিন্তু আরবি হরফ না জানলে সেই স্বপ্ন পূরণ করা কঠিন। Horof অ্যাপটি তৈরি হয়েছে সেই প্রথম পদক্ষেপটা সহজ করে দেওয়ার জন্য — যাতে শিশুরা খেলার ছলে আরবি হরফ শিখতে পারে এবং কুরআন পড়ার পথে এগিয়ে যেতে পারে।',
        ),
        const SizedBox(height: 20),
        _buildVersionBadge(isBangla: true),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildEnglishContent() {
    return Column(
      children: [
        _buildHeroCard(isBangla: false),
        const SizedBox(height: 16),
        _buildInfoCard(
          icon: Icons.auto_awesome_rounded,
          iconColor: HorofTheme.sunnyGold,
          title: 'About the App',
          content:
              'Horof is a dedicated Arabic alphabet learning app designed for children. Through this app, children can easily learn Arabic letters using fun, colorful cards and clear audio pronunciation. Each letter includes both Bangla and English pronunciation.',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.stars_rounded,
          iconColor: const Color(0xFFFF9233),
          title: 'Key Features',
          content:
              '✅ All 30 Arabic letters in one place\n'
              '✅ Bangla and English pronunciation for each letter\n'
              '✅ Clear and accurate audio pronunciation\n'
              '✅ Colorful and engaging 3D card design\n'
              '✅ Tap any card to hear its pronunciation\n'
              '✅ Works 100% offline without internet\n'
              '✅ No ads, completely free\n'
              '✅ Child-friendly simple interface\n'
              '✅ Right-to-left Arabic layout (RTL)',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.school_rounded,
          iconColor: HorofTheme.skyBlue,
          title: 'Why Use Horof?',
          content:
              '📌 Correct Arabic Pronunciation: Each letter has its own audio recording to help children learn accurate pronunciation.\n\n'
              '📌 Engaging Design: Colorful 3D cards keep children\'s attention and make learning enjoyable.\n\n'
              '📌 Offline Use: Once installed, it works anytime — no internet needed.\n\n'
              '📌 Safe & Clean: No advertisements, tracking, or pop-ups — only an optional Google Play Store rating option in the menu.',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.menu_book_rounded,
          iconColor: HorofTheme.mintTeal,
          title: 'Arabic Letters Included',
          content:
              'This app includes all 30 Arabic letters:\n\n'
              '${_formattedLetterList(isBangla: false)}',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.person_rounded,
          iconColor: const Color(0xFF2ECC8B),
          title: 'Developer & Contact Info',
          content:
              '👨‍💻 Developer: Tauhidul Islam\n'
              '📧 Email: $_contactEmail\n'
              '🌍 Country: Bangladesh\n'
              '📱 App Type: Children\'s Educational\n'
              '🗓️ Release Year: 2026\n\n'
              'This app was created to help children learn the Arabic alphabet as a joyful foundation for reading the Quran.',
          trailing: _buildCopyEmailButton(isBangla: false),
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.child_care_rounded,
          iconColor: HorofTheme.coralPink,
          title: 'Age Rating & Child Safety',
          content:
              '👶 Suitable Age: 3 years and above\n'
              '🔞 Content Rating: Everyone\n'
              '🛡️ Child Safety: Complies with COPPA & Google Play Families Policy\n'
              '📵 Data Collection: Zero personal data collected\n'
              '🚫 Advertisements: No ads or in-app purchases\n'
              '💰 Price: Completely Free',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.update_rounded,
          iconColor: HorofTheme.mintTeal,
          title: 'Version Info',
          content:
              '📱 Current Version: $_version\n'
              '🤖 Supported Android: Android 7.0 and above',
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.favorite_rounded,
          iconColor: HorofTheme.coralPink,
          title: 'Our Inspiration',
          content:
              'Every Muslim child dreams of learning to read the Quran. Without knowing the Arabic alphabet, that journey is hard to begin. Horof was created to make that first step simple and joyful — so children can learn the Arabic letters through play.',
        ),
        const SizedBox(height: 20),
        _buildVersionBadge(isBangla: false),
        const SizedBox(height: 20),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Reusable Presentation Cards
  // -------------------------------------------------------------------------

  Widget _buildCopyEmailButton({required bool isBangla}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: OutlinedButton.icon(
        onPressed: () => _copyEmail(isBangla),
        style: OutlinedButton.styleFrom(
          foregroundColor: HorofTheme.primaryBlue,
          side: const BorderSide(color: HorofTheme.primaryBlue),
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

  Widget _buildHeroCard({required bool isBangla}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
      decoration: BoxDecoration(
        gradient: HorofTheme.heroGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: HorofTheme.primaryBlue.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Image.asset(
              'assets/horof_logo.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(
                    Icons.menu_book_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Horof',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isBangla ? 'আরবি হরফ শেখার অ্যাপ' : 'Arabic Alphabet Learning App',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isBangla
                        ? 'ভার্সন $_version  •  বিনামূল্যে  •  বিজ্ঞাপনমুক্ত'
                        : 'Version $_version  •  Free  •  Ad-Free',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatChip(
                  icon: Icons.menu_book_rounded,
                  label: isBangla ? '৩০ হরফ' : '30 Letters',
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  icon: Icons.volume_up_rounded,
                  label: isBangla ? 'অডিও' : 'Audio',
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  icon: Icons.wifi_off_rounded,
                  label: isBangla ? 'অফলাইন' : 'Offline',
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  icon: Icons.child_care_rounded,
                  label: isBangla ? 'বয়স ৩+' : 'Age 3+',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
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
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: HorofTheme.primaryBlue.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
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
                    color: Color(0xFF1F2D3D),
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

  Widget _buildVersionBadge({required bool isBangla}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HorofTheme.sunnyGold.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: HorofTheme.sunnyGold.withValues(alpha: 0.55),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFD68000), size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isBangla
                  ? 'অভিভাবকদের জন্য: Horof ভালো লাগলে মেনু থেকে "অ্যাপ রেটিং দিন" অপশনে গিয়ে প্লে স্টোরে রেটিং দিতে পারেন।'
                  : 'For Parents: If your family enjoys Horof, you can rate it on Google Play via "Rate App" in the menu.',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFFB36800),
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
