import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'about_page.dart';
import 'alphabet_data.dart';
import 'app_language.dart';
import 'app_theme.dart';
import 'audio_service.dart';
import 'privacy_policy_page.dart';
import 'widgets/alphabet_card.dart';
import 'widgets/quiz_mode_view.dart';
import 'widgets/spotlight_stage.dart';

// ---------------------------------------------------------------------------
// Application Entry Point
// ---------------------------------------------------------------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load saved default language before mounting so the initial frame matches it.
  await loadDefaultAppLanguage();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(HorofTheme.systemUiStyle);
  runApp(const MyApp());
}

/// Root Material application configuring theme and optional test dependencies.
class MyApp extends StatelessWidget {
  final HorofAudioPlayer? audioPlayer;
  final Future<void> Function()? onOpenStoreListing;
  final Random? quizRandom;

  const MyApp({
    super.key,
    this.audioPlayer,
    this.onOpenStoreListing,
    this.quizRandom,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Horof',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: HorofTheme.skyBlue,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
      ),
      home: HorofHomePage(
        audioPlayer: audioPlayer,
        onOpenStoreListing: onOpenStoreListing,
        quizRandom: quizRandom,
      ),
    );
  }
}

/// Primary Horof home screen combining Learn (spotlight + RTL grid) and Play (quiz) modes.
class HorofHomePage extends StatefulWidget {
  final HorofAudioPlayer? audioPlayer;
  final Future<void> Function()? onOpenStoreListing;
  final Random? quizRandom;

  const HorofHomePage({
    super.key,
    this.audioPlayer,
    this.onOpenStoreListing,
    this.quizRandom,
  });

  @override
  State<HorofHomePage> createState() => _HorofHomePageState();
}

class _HorofHomePageState extends State<HorofHomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final HorofAudioPlayer _audioPlayer;
  late final bool _ownsAudioPlayer;
  StreamSubscription<void>? _audioCompleteSub;
  int? _playingIndex;
  int? _selectedIndex;
  final Set<int> _exploredIndices = {};
  bool _isQuizMode = false;
  bool _precachedLogo = false;

  // -------------------------------------------------------------------------
  // Lifecycle & Audio Initialization
  // -------------------------------------------------------------------------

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

  // -------------------------------------------------------------------------
  // Letter Selection, Mode Switching & Audio Playback
  // -------------------------------------------------------------------------

  void _selectAndPlay(int index) {
    if (index < 0 || index >= arabicAlphabetList.length) return;
    setState(() {
      _selectedIndex = index;
      _exploredIndices.add(index);
    });
    unawaited(_playLetter(index, arabicAlphabetList[index]));
  }

  void _stepLetter(int delta) {
    final total = arabicAlphabetList.length;
    final current = _selectedIndex ?? 0;
    final nextIndex = (current + delta + total) % total;
    _selectAndPlay(nextIndex);
  }

  Future<void> _playSingleLetter(ArabicLetter letter) async {
    final index = arabicAlphabetList.indexOf(letter);
    await _playLetter(index >= 0 ? index : -1, letter);
  }

  void _switchMode(bool quizMode) {
    if (_isQuizMode == quizMode) return;
    setState(() {
      _isQuizMode = quizMode;
      _playingIndex = null;
    });
    unawaited(_audioPlayer.stop());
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

  // -------------------------------------------------------------------------
  // Google Play Store Rating Prompt
  // -------------------------------------------------------------------------

  Future<void> _rateApp() async {
    final isBangla = appLanguageBangla.value;
    if (!mounted) return;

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
            color: HorofTheme.primaryBlue,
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
              backgroundColor: HorofTheme.primaryBlue,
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

  // -------------------------------------------------------------------------
  // Root Scaffold, Footer & Responsive Scroll Viewport
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: HorofTheme.systemUiStyle,
      child: ValueListenableBuilder<bool>(
        valueListenable: appLanguageBangla,
        builder: (context, isBangla, _) {
          return Scaffold(
            key: _scaffoldKey,
            drawer: _buildDrawer(context, isBangla),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                color: HorofTheme.bottomBarBg,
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
                        color: HorofTheme.primaryBlue,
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
                gradient: HorofTheme.scaffoldGradient,
              ),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _SkyBackdropPainter()),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Guard against transient 0x0 initial layout frames on some devices.
                        if (constraints.maxWidth <= 0 ||
                            constraints.maxHeight <= 0) {
                          return const SizedBox.shrink();
                        }

                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 960),
                            // Wrap CustomScrollView in RTL so RenderViewport orders Arabic cards
                            // right-to-left while keeping header, spotlight, and quiz LTR.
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
                                  SliverToBoxAdapter(
                                    child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: _buildModeSwitcher(isBangla),
                                    ),
                                  ),
                                  if (!_isQuizMode) ...[
                                    SliverToBoxAdapter(
                                      child: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: SpotlightStage(
                                          selectedIndex: _selectedIndex,
                                          isPlaying: _selectedIndex != null &&
                                              _playingIndex == _selectedIndex,
                                          isBangla: isBangla,
                                          exploredCount:
                                              _exploredIndices.length,
                                          totalCount: arabicAlphabetList.length,
                                          onStartOrReplay: () =>
                                              _selectAndPlay(
                                                _selectedIndex ?? 0,
                                              ),
                                          onPrevious: () => _stepLetter(-1),
                                          onNext: () => _stepLetter(1),
                                        ),
                                      ),
                                    ),
                                    SliverPadding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16.0,
                                        4.0,
                                        16.0,
                                        32.0,
                                      ),
                                      sliver: SliverGrid(
                                        gridDelegate:
                                            const SliverGridDelegateWithMaxCrossAxisExtent(
                                          maxCrossAxisExtent: 126,
                                          crossAxisSpacing: 14,
                                          mainAxisSpacing: 16,
                                          childAspectRatio: 0.86,
                                        ),
                                        delegate: SliverChildBuilderDelegate(
                                          (context, index) {
                                            final letter =
                                                arabicAlphabetList[index];
                                            final colorSet = horofCardColors[
                                                index % horofCardColors.length];
                                            return AlphabetCard(
                                              key: ValueKey(
                                                'alphabet_card_$index',
                                              ),
                                              index: index,
                                              alphabet: letter.arabic,
                                              pronunciation:
                                                  letter.pronunciation(
                                                isBangla: isBangla,
                                              ),
                                              isPlaying: _playingIndex == index,
                                              isSelected:
                                                  _selectedIndex == index,
                                              isExplored: _exploredIndices
                                                  .contains(index),
                                              colorSet: colorSet,
                                              onTap: () =>
                                                  _selectAndPlay(index),
                                            );
                                          },
                                          childCount: arabicAlphabetList.length,
                                        ),
                                      ),
                                    ),
                                  ] else
                                    SliverPadding(
                                      padding: const EdgeInsets.only(bottom: 32),
                                      sliver: SliverToBoxAdapter(
                                        child: Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: QuizModeView(
                                            isBangla: isBangla,
                                            isPlayingAudio:
                                                _playingIndex != null,
                                            onPlayLetter: _playSingleLetter,
                                            availableHeight:
                                                constraints.maxHeight,
                                            random: widget.quizRandom,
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
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Top Header Bar & Action Buttons
  // -------------------------------------------------------------------------

  Widget _buildHeaderActionTile({
    required Key buttonKey,
    required String semanticLabel,
    required VoidCallback onTap,
    required Widget child,
    double? width,
    EdgeInsetsGeometry? padding,
  }) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: HorofTheme.mintTeal.withValues(alpha: 0.26),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: HorofTheme.primaryBlue.withValues(alpha: 0.13),
              offset: const Offset(0, 4),
              blurRadius: 10,
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: buttonKey,
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              width: width,
              height: 48,
              padding: padding,
              alignment: Alignment.center,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isBangla) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 10.0),
      child: Row(
        children: [
          _buildHeaderActionTile(
            buttonKey: const ValueKey('menu_button'),
            semanticLabel: isBangla ? 'মেনু খুলুন' : 'Open menu',
            width: 48,
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: const Icon(
              Icons.menu_rounded,
              color: HorofTheme.primaryBlue,
              size: 25,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  key: const ValueKey('header_brand_title'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: HorofTheme.primaryBlue.withValues(alpha: 0.16),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: Image.asset(
                          'assets/horof_logo.png',
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Horof',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: HorofTheme.primaryBlue,
                                height: 1.0,
                                letterSpacing: 0.3,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.auto_awesome_rounded,
                              color: HorofTheme.sunnyGold,
                              size: 16,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isBangla ? 'আরবি হরফ' : 'Arabic Alphabet',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0E7C8D),
                            height: 1.1,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _buildHeaderActionTile(
            buttonKey: const ValueKey('language_toggle_button'),
            semanticLabel:
                isBangla ? 'Switch to English' : 'বাংলায় পরিবর্তন করুন',
            padding: const EdgeInsets.only(left: 8, right: 12),
            onTap: () {
              appLanguageBangla.value = !appLanguageBangla.value;
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: HorofTheme.heroGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.translate_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isBangla ? 'EN' : 'বাং',
                  style: const TextStyle(
                    color: HorofTheme.primaryBlue,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Learn / Play Mode Switcher
  // -------------------------------------------------------------------------

  Widget _buildModeSwitcher(bool isBangla) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 2.0, 16.0, 10.0),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: HorofTheme.mintTeal.withValues(alpha: 0.24),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: HorofTheme.primaryBlue.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildModeTab(
                tabKey: const ValueKey('mode_learn_button'),
                icon: Icons.menu_book_rounded,
                label: isBangla ? 'হরফ শিখো' : 'Learn',
                isActive: !_isQuizMode,
                activeGradient: HorofTheme.heroGradient,
                activeForeground: Colors.white,
                onTap: () => _switchMode(false),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildModeTab(
                tabKey: const ValueKey('mode_quiz_button'),
                icon: Icons.extension_rounded,
                label: isBangla ? 'খেলো ও খুঁজো' : 'Play',
                isActive: _isQuizMode,
                activeGradient: HorofTheme.goldGradient,
                activeForeground: const Color(0xFF422200),
                onTap: () => _switchMode(true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeTab({
    required Key tabKey,
    required IconData icon,
    required String label,
    required bool isActive,
    required LinearGradient activeGradient,
    required Color activeForeground,
    required VoidCallback onTap,
  }) {
    final foreground = isActive ? activeForeground : HorofTheme.primaryBlue;
    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          key: tabKey,
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              gradient: isActive ? activeGradient : null,
              borderRadius: BorderRadius.circular(22),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: activeGradient.colors.last.withValues(
                          alpha: 0.28,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: foreground, size: 19),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Navigation Drawer & Default Language Settings
  // -------------------------------------------------------------------------

  Widget _buildDrawer(BuildContext context, bool isBangla) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(
          gradient: HorofTheme.scaffoldGradient,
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
                        gradient: HorofTheme.heroGradient,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: HorofTheme.primaryBlue.withValues(alpha: 0.25),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/horof_logo.png',
                              width: 76,
                              height: 76,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const SizedBox(
                                  width: 76,
                                  height: 76,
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
                    _buildDefaultLanguageCard(isBangla),
                    _buildDrawerItem(
                      itemKey: const ValueKey('drawer_rate_app'),
                      icon: Icons.star_rounded,
                      iconColor: HorofTheme.sunnyGold,
                      label: isBangla ? 'অ্যাপ রেটিং দিন ⭐' : 'Rate App ⭐',
                      onTap: () {
                        Navigator.pop(context);
                        _rateApp();
                      },
                    ),
                    _buildDrawerItem(
                      itemKey: const ValueKey('drawer_about_app'),
                      icon: Icons.info_rounded,
                      iconColor: HorofTheme.skyBlue,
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
                      iconColor: HorofTheme.mintTeal,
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
                    HorofCopyrightFooter(
                      key: const ValueKey('drawer_copyright_text'),
                      isBangla: isBangla,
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
          shadowColor: HorofTheme.primaryBlue.withValues(alpha: 0.15),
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
                        color: Color(0xFF1F2D3D),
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

  Widget _buildDefaultLanguageCard(bool isBangla) {
    return ValueListenableBuilder<bool>(
      valueListenable: defaultLanguageBangla,
      builder: (context, defaultIsBangla, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Container(
            key: const ValueKey('drawer_default_language'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: HorofTheme.primaryBlue.withValues(alpha: 0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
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
                        color: HorofTheme.primaryBlue.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.translate_rounded,
                        color: HorofTheme.primaryBlue,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isBangla ? 'ডিফল্ট ভাষা' : 'Default Language',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F2D3D),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isBangla
                                ? 'অ্যাপ খুললেই এই ভাষা চালু হবে'
                                : 'Used when the app opens',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: HorofTheme.softSurfaceTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildDefaultLanguageOption(
                          optionKey: const ValueKey('default_lang_bangla_button'),
                          label: 'বাংলা',
                          selected: defaultIsBangla,
                          onTap: () => unawaited(
                            setDefaultAppLanguage(isBangla: true),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildDefaultLanguageOption(
                          optionKey:
                              const ValueKey('default_lang_english_button'),
                          label: 'English',
                          selected: !defaultIsBangla,
                          onTap: () => unawaited(
                            setDefaultAppLanguage(isBangla: false),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDefaultLanguageOption({
    required Key optionKey,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final foreground = selected ? Colors.white : HorofTheme.primaryBlue;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          key: optionKey,
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              gradient: selected ? HorofTheme.heroGradient : null,
              borderRadius: BorderRadius.circular(11),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: HorofTheme.primaryBlue.withValues(alpha: 0.22),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      Icon(Icons.check_rounded, color: foreground, size: 16),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Translucent Sky Backdrop Painter
// ---------------------------------------------------------------------------

/// Renders soft decorative clouds, sparkles, and an arch motif behind content.
class _SkyBackdropPainter extends CustomPainter {
  const _SkyBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final archPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final archCenterX = size.width * 0.5;
    final archTop = size.height * 0.06;
    final archWidth = (size.width * 0.72).clamp(180.0, 520.0);
    final archPath = Path()
      ..moveTo(archCenterX - archWidth / 2, size.height * 0.44)
      ..lineTo(archCenterX - archWidth / 2, archTop + archWidth * 0.36)
      ..quadraticBezierTo(
        archCenterX - archWidth / 2,
        archTop + 26,
        archCenterX,
        archTop,
      )
      ..quadraticBezierTo(
        archCenterX + archWidth / 2,
        archTop + 26,
        archCenterX + archWidth / 2,
        archTop + archWidth * 0.36,
      )
      ..lineTo(archCenterX + archWidth / 2, size.height * 0.44);
    canvas.drawPath(archPath, archPaint);

    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.48);
    _drawCloud(canvas, Offset(size.width * 0.14, size.height * 0.18), 38, cloudPaint);
    _drawCloud(canvas, Offset(size.width * 0.86, size.height * 0.76), 44, cloudPaint);

    final starPaint = Paint()
      ..color = HorofTheme.sunnyGold.withValues(alpha: 0.24);
    _drawSparkle(canvas, Offset(size.width * 0.86, size.height * 0.14), 11, starPaint);
    _drawSparkle(canvas, Offset(size.width * 0.12, size.height * 0.62), 9, starPaint);
    _drawSparkle(canvas, Offset(size.width * 0.90, size.height * 0.46), 7, starPaint);
  }

  void _drawCloud(Canvas canvas, Offset center, double radius, Paint paint) {
    canvas.drawCircle(center, radius * 0.56, paint);
    canvas.drawCircle(
      center.translate(-radius * 0.46, radius * 0.12),
      radius * 0.40,
      paint,
    );
    canvas.drawCircle(
      center.translate(radius * 0.46, radius * 0.14),
      radius * 0.36,
      paint,
    );
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
