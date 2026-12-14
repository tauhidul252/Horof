import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'about_page.dart';
import 'alphabet_data.dart';
import 'app_language.dart';
import 'audio_service.dart';
import 'parental_gate.dart';
import 'privacy_policy_page.dart';

const SystemUiOverlayStyle _horofSystemUiStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.dark,
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(_horofSystemUiStyle);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final HorofAudioPlayer? audioPlayer;
  final Future<void> Function()? onOpenStoreListing;

  const MyApp({
    super.key,
    this.audioPlayer,
    this.onOpenStoreListing,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Horof',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5A189A),
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
      ),
      home: HorofHomePage(
        audioPlayer: audioPlayer,
        onOpenStoreListing: onOpenStoreListing,
      ),
    );
  }
}

class CardColorSet {
  final Color base;
  final Color shadow;
  const CardColorSet(this.base, this.shadow);
}

class HorofHomePage extends StatefulWidget {
  final HorofAudioPlayer? audioPlayer;
  final Future<void> Function()? onOpenStoreListing;

  const HorofHomePage({
    super.key,
    this.audioPlayer,
    this.onOpenStoreListing,
  });

  @override
  State<HorofHomePage> createState() => _HorofHomePageState();
}

class _HorofHomePageState extends State<HorofHomePage> {
  static const List<CardColorSet> _cardColors = [
    CardColorSet(Color(0xFFFF6B6B), Color(0xFFC92A2A)),
    CardColorSet(Color(0xFF4ECDC4), Color(0xFF0B7285)),
    CardColorSet(Color(0xFFFFD166), Color(0xFFE67700)),
    CardColorSet(Color(0xFF118AB2), Color(0xFF073B4C)),
    CardColorSet(Color(0xFF9D4EDD), Color(0xFF5A189A)),
    CardColorSet(Color(0xFF06D6A0), Color(0xFF028090)),
    CardColorSet(Color(0xFFFF9F1C), Color(0xFFD62828)),
    CardColorSet(Color(0xFFEF476F), Color(0xFF9E0059)),
  ];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final HorofAudioPlayer _audioPlayer;
  late final bool _ownsAudioPlayer;
  StreamSubscription<void>? _audioCompleteSub;
  int? _playingIndex;
  bool _precachedLogo = false;

  @override
  void initState() {
    super.initState();
    _ownsAudioPlayer = widget.audioPlayer == null;
    _audioPlayer = widget.audioPlayer ?? SharedHorofAudioPlayer();
    _audioCompleteSub = _audioPlayer.onComplete.listen((_) {
      if (mounted && _playingIndex != null) {
        setState(() => _playingIndex = null);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precachedLogo) {
      _precachedLogo = true;
      unawaited(precacheImage(const AssetImage('assets/horof_logo.png'), context));
    }
  }

  @override
  void dispose() {
    _audioCompleteSub?.cancel();
    if (_ownsAudioPlayer) {
      unawaited(_audioPlayer.dispose());
    }
    super.dispose();
  }

  Future<void> _playLetter(int index, ArabicLetter letter) async {
    setState(() => _playingIndex = index);
    try {
      await _audioPlayer.playAsset(letter.audioAsset);
    } catch (e) {
      debugPrint('Audio Error (${letter.audioAsset}): $e');
      if (mounted && _playingIndex == index) {
        setState(() => _playingIndex = null);
      }
    }
  }

  Future<void> _rateApp() async {
    final isBangla = appLanguageBangla.value;
    final passedGate = await showParentalGate(context, isBangla: isBangla);
    if (!passedGate || !mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        title: Text(
          isBangla ? 'গুগল প্লে স্টোরে রেটিং দিন' : 'Rate Horof on Google Play',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: Color(0xFF5A189A),
            fontSize: 20,
          ),
        ),
        content: Text(
          isBangla
              ? 'Horof অ্যাপটি আপনার সন্তানের শেখায় সহায়ক হলে অনুগ্রহ করে গুগল প্লে স্টোরে আপনার মতামত ও রেটিং দিন।'
              : 'If Horof helps your child learn the Arabic alphabet, please share your feedback on Google Play.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.5),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(minimumSize: const Size(88, 48)),
            child: Text(
              isBangla ? 'পরে' : 'Later',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            key: const ValueKey('rate_open_store_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5A189A),
              foregroundColor: Colors.white,
              minimumSize: const Size(128, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(dialogContext);
              try {
                if (widget.onOpenStoreListing != null) {
                  await widget.onOpenStoreListing!();
                } else {
                  await InAppReview.instance.openStoreListing();
                }
              } catch (_) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      isBangla
                          ? 'প্লে-স্টোর ওপেন করা যাচ্ছে না।'
                          : 'Could not open Google Play Store.',
                    ),
                  ),
                );
              }
            },
            child: Text(
              isBangla ? 'প্লে স্টোরে যান' : 'Open Play Store',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _horofSystemUiStyle,
      child: ValueListenableBuilder<bool>(
        valueListenable: appLanguageBangla,
        builder: (context, isBangla, _) {
          return Scaffold(
            key: _scaffoldKey,
            drawer: _buildDrawer(context, isBangla),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFE0F7FA),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: const SafeArea(
                top: false,
                child: SizedBox(
                  height: 44,
                  child: Center(
                    child: Text(
                      'A Product of Bangladesh 🇧🇩',
                      style: TextStyle(
                        color: Color(0xFF5A189A),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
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
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
                      return const SizedBox.shrink();
                    }

                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 960),
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: CustomScrollView(
                            physics: const BouncingScrollPhysics(),
                            slivers: [
                              SliverToBoxAdapter(
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: _buildHeader(isBangla),
                                ),
                              ),
                              SliverPadding(
                                padding: const EdgeInsets.only(
                                  left: 16.0,
                                  right: 16.0,
                                  bottom: 32.0,
                                ),
                                sliver: SliverGrid(
                                  gridDelegate:
                                      const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 130,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 20,
                                    childAspectRatio: 0.85,
                                  ),
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final letter = arabicAlphabetList[index];
                                      final colorSet =
                                          _cardColors[index % _cardColors.length];
                                      return AlphabetCard(
                                        key: ValueKey('alphabet_card_$index'),
                                        index: index,
                                        alphabet: letter.arabic,
                                        pronunciation: letter.pronunciation(
                                          isBangla: isBangla,
                                        ),
                                        isPlaying: _playingIndex == index,
                                        color: colorSet.base,
                                        shadowColor: colorSet.shadow,
                                        onTap: () => _playLetter(index, letter),
                                      );
                                    },
                                    childCount: arabicAlphabetList.length,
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
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(bool isBangla) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: isBangla ? 'মেনু খুলুন' : 'Open menu',
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              elevation: 3,
              shadowColor: Colors.black26,
              child: InkWell(
                key: const ValueKey('menu_button'),
                borderRadius: BorderRadius.circular(14),
                onTap: () => _scaffoldKey.currentState?.openDrawer(),
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.menu_rounded,
                    color: Color(0xFF5A189A),
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    offset: Offset(0, 4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFD166),
                      size: 24,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isBangla ? 'Horof - আরবি হরফ' : 'Horof - Arabic',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF5A189A),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFD166),
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            button: true,
            label: isBangla ? 'Switch to English' : 'বাংলায় পরিবর্তন করুন',
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                key: const ValueKey('language_toggle_button'),
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  appLanguageBangla.value = !appLanguageBangla.value;
                },
                child: Ink(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5A189A), Color(0xFF9D4EDD)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.translate_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isBangla ? 'EN' : 'BN',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, bool isBangla) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE0F7FA), Color(0xFFF3E5F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF5A189A), Color(0xFF9D4EDD)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              'assets/horof_logo.png',
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const SizedBox(
                                  width: 70,
                                  height: 70,
                                  child: Center(
                                    child: Icon(
                                      Icons.menu_book_rounded,
                                      color: Colors.white,
                                      size: 40,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Horof',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            isBangla
                                ? 'আরবি হরফ শেখার অ্যাপ'
                                : 'Arabic Alphabet Learning App',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildDrawerItem(
                      itemKey: const ValueKey('drawer_rate_app'),
                      icon: Icons.star_rounded,
                      iconColor: const Color(0xFFFFD166),
                      label: isBangla ? 'অ্যাপ রেটিং দিন ⭐' : 'Rate App ⭐',
                      onTap: () {
                        Navigator.pop(context);
                        _rateApp();
                      },
                    ),
                    _buildDrawerItem(
                      itemKey: const ValueKey('drawer_about_app'),
                      icon: Icons.info_rounded,
                      iconColor: const Color(0xFF118AB2),
                      label: isBangla ? 'অ্যাপ সম্পর্কে' : 'About App',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AboutPage()),
                        );
                      },
                    ),
                    _buildDrawerItem(
                      itemKey: const ValueKey('drawer_privacy_policy'),
                      icon: Icons.shield_rounded,
                      iconColor: const Color(0xFF06D6A0),
                      label: isBangla ? 'প্রাইভেসি পলিসি' : 'Privacy Policy',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PrivacyPolicyPage(),
                          ),
                        );
                      },
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        isBangla
                            ? '© ${DateTime.now().year} Horof. সর্বস্বত্ব সংরক্ষিত।'
                            : '© ${DateTime.now().year} Horof. All Rights Reserved.',
                        style: TextStyle(color: Colors.grey[700], fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required Key itemKey,
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          elevation: 2,
          shadowColor: Colors.black26,
          child: InkWell(
            key: itemKey,
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AlphabetCard extends StatefulWidget {
  final int index;
  final String alphabet;
  final String pronunciation;
  final bool isPlaying;
  final Color color;
  final Color shadowColor;
  final VoidCallback onTap;

  const AlphabetCard({
    super.key,
    required this.index,
    required this.alphabet,
    required this.pronunciation,
    required this.isPlaying,
    required this.color,
    required this.shadowColor,
    required this.onTap,
  });

  @override
  State<AlphabetCard> createState() => _AlphabetCardState();
}

class _AlphabetCardState extends State<AlphabetCard> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    widget.onTap();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final isActive = _isPressed || widget.isPlaying;
    return Semantics(
      button: true,
      label: '${widget.alphabet}, ${widget.pronunciation}',
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          margin: EdgeInsets.only(top: _isPressed ? 8.0 : 0.0),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: widget.isPlaying
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.35),
              width: widget.isPlaying ? 4 : 3,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: widget.shadowColor,
                      offset: const Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: widget.shadowColor,
                      offset: const Offset(0, 8),
                      blurRadius: 0,
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.alphabet,
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.1,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(0, 3),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Flexible(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        offset: Offset(0, 2),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.pronunciation,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: widget.shadowColor,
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
  }
}
