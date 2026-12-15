import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../alphabet_data.dart';
import '../app_theme.dart';

/// Interactive "Listen & Find the Letter" mini-game for children.
///
/// Plays an Arabic letter sound, presents 4 colorful choices scaled to the
/// screen viewport, tracks score/streak, and waits for a manual "Next" tap
/// after each correct answer.
class QuizModeView extends StatefulWidget {
  final bool isBangla;
  final bool isPlayingAudio;
  final Future<void> Function(ArabicLetter letter) onPlayLetter;
  final double? availableHeight;
  final Random? random;

  const QuizModeView({
    super.key,
    required this.isBangla,
    required this.isPlayingAudio,
    required this.onPlayLetter,
    this.availableHeight,
    this.random,
  });

  @override
  State<QuizModeView> createState() => _QuizModeViewState();
}

class _QuizModeViewState extends State<QuizModeView> {
  late final Random _rng;
  late int _targetIndex;
  late List<int> _options;
  final Set<int> _wrongChoices = {};
  bool _answeredCorrectly = false;
  int _score = 0;
  int _streak = 0;

  // -------------------------------------------------------------------------
  // Quiz Lifecycle & Round Generation
  // -------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _rng = widget.random ?? Random();
    _initRoundData();
    // Defer initial playback until after the first frame to avoid mutating parent state mid-build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(widget.onPlayLetter(arabicAlphabetList[_targetIndex]));
      }
    });
  }

  ({int target, List<int> options}) _pickRoundData({int? avoidIndex}) {
    int target = _rng.nextInt(arabicAlphabetList.length);
    if (avoidIndex != null &&
        arabicAlphabetList.length > 1 &&
        target == avoidIndex) {
      target = (target + 1) % arabicAlphabetList.length;
    }

    final optionSet = <int>{target};
    while (optionSet.length < 4) {
      optionSet.add(_rng.nextInt(arabicAlphabetList.length));
    }
    final shuffled = optionSet.toList()..shuffle(_rng);
    return (target: target, options: shuffled);
  }

  void _initRoundData() {
    final round = _pickRoundData();
    _targetIndex = round.target;
    _options = round.options;
  }

  void _generateRound({bool playAudio = true, int? avoidIndex}) {
    final round = _pickRoundData(avoidIndex: avoidIndex);

    setState(() {
      _targetIndex = round.target;
      _options = round.options;
      _wrongChoices.clear();
      _answeredCorrectly = false;
    });

    if (playAudio) {
      unawaited(widget.onPlayLetter(arabicAlphabetList[round.target]));
    }
  }

  void _handleChoiceTap(int index) {
    if (_answeredCorrectly) return;

    if (index == _targetIndex) {
      setState(() {
        _answeredCorrectly = true;
        _score += 1;
        _streak += 1;
      });
      unawaited(widget.onPlayLetter(arabicAlphabetList[_targetIndex]));
    } else if (!_wrongChoices.contains(index)) {
      setState(() {
        _wrongChoices.add(index);
        _streak = 0;
      });
    }
  }

  // -------------------------------------------------------------------------
  // Quiz Header, Audio Prompt & Responsive Choice Grid
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isBangla = widget.isBangla;
    final targetLetter = arabicAlphabetList[_targetIndex];
    final viewportHeight =
        widget.availableHeight ?? MediaQuery.sizeOf(context).height;
    final isCompactHeight = viewportHeight < 680;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Column(
        key: const ValueKey('quiz_mode_view'),
        children: [
          Row(
            children: [
              _StatPill(
                icon: Icons.star_rounded,
                iconColor: HorofTheme.sunnyGold,
                label: isBangla ? 'স্কোর: $_score' : 'Score: $_score',
              ),
              const SizedBox(width: 10),
              _StatPill(
                icon: Icons.local_fire_department_rounded,
                iconColor: HorofTheme.coralPink,
                label: isBangla ? 'ধারাবাহিক: $_streak' : 'Streak: $_streak',
              ),
            ],
          ),
          SizedBox(height: isCompactHeight ? 10 : 12),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: isCompactHeight ? 12 : 15,
            ),
            decoration: BoxDecoration(
              gradient: HorofTheme.heroGradient,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.45),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: HorofTheme.primaryBlue.withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  _answeredCorrectly
                      ? (isBangla
                          ? 'দারুণ! এটি "${targetLetter.pronunciation(isBangla: true)}" 🌟'
                          : 'Awesome! That is "${targetLetter.pronunciation(isBangla: false)}" 🌟')
                      : (_wrongChoices.isNotEmpty
                          ? (isBangla
                              ? 'আবার চেষ্টা করো! 💪'
                              : 'Try again! 💪')
                          : (isBangla
                              ? 'আওয়াজটি শুনে সঠিক হরফটি বাছাই করো!'
                              : 'Listen and tap the matching letter!')),
                  key: const ValueKey('quiz_status_text'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isCompactHeight ? 16 : 17,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  key: const ValueKey('quiz_replay_button'),
                  onPressed: () => widget.onPlayLetter(targetLetter),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HorofTheme.sunnyGold,
                    foregroundColor: const Color(0xFF3E2700),
                    minimumSize: const Size(168, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  icon: Icon(
                    widget.isPlayingAudio
                        ? Icons.graphic_eq_rounded
                        : Icons.volume_up_rounded,
                    size: 22,
                  ),
                  label: Text(
                    isBangla ? 'আওয়াজ শুনো' : 'Hear Sound',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isCompactHeight ? 10 : 14),
          LayoutBuilder(
            builder: (context, constraints) {
              // Scale card dimensions proportionally from viewport height so the "Next"
              // CTA remains comfortably visible below the 2x2 grid on portrait phones.
              final availableWidth = constraints.maxWidth;
              final isWideLayout = availableWidth >= 560;
              final crossAxisCount = isWideLayout ? 4 : 2;
              final gridMaxWidth = isWideLayout
                  ? min(availableWidth, 640.0)
                  : min(availableWidth, 368.0);
              final spacing = isWideLayout
                  ? 16.0
                  : (gridMaxWidth * 0.04).clamp(10.0, 16.0);
              final tileWidth =
                  (gridMaxWidth - spacing * (crossAxisCount - 1)) /
                      crossAxisCount;
              final double aspectRatio;
              if (isWideLayout) {
                aspectRatio = 1.0;
              } else {
                final reservedHeight = isCompactHeight ? 375.0 : 405.0;
                final maxGridHeight =
                    (viewportHeight - reservedHeight).clamp(215.0, 345.0);
                final maxTileHeight = (maxGridHeight - spacing) / 2;
                final maxTileH = max(84.0, tileWidth * 0.92);
                final minTileH = min(105.0, maxTileH);
                final targetTileHeight = maxTileHeight.clamp(minTileH, maxTileH);
                aspectRatio = (tileWidth / targetTileHeight).clamp(1.06, 1.38);
              }
              final glyphFontSize =
                  (tileWidth * 0.34).clamp(34.0, 62.0);

              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: gridMaxWidth),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _options.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                      childAspectRatio: aspectRatio,
                    ),
                    itemBuilder: (context, pos) {
                      final letterIndex = _options[pos];
                      final letter = arabicAlphabetList[letterIndex];
                      final colorSet = horofCardColors[
                          letterIndex % horofCardColors.length];
                      final isCorrect =
                          _answeredCorrectly && letterIndex == _targetIndex;
                      final isWrong = _wrongChoices.contains(letterIndex);

                      return Semantics(
                        button: true,
                        label: letter.pronunciation(isBangla: isBangla),
                        child: GestureDetector(
                          key: ValueKey('quiz_option_$letterIndex'),
                          onTap: () => _handleChoiceTap(letterIndex),
                          child: AnimatedOpacity(
                            opacity: isWrong ? 0.42 : 1.0,
                            duration: const Duration(milliseconds: 180),
                            child: AnimatedScale(
                              scale: isCorrect ? 1.04 : 1.0,
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOutBack,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      colorSet.highlight,
                                      colorSet.base,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: isCorrect
                                        ? HorofTheme.sunnyGold
                                        : Colors.white.withValues(alpha: 0.65),
                                    width: isCorrect ? 4 : 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorSet.shadow,
                                      offset: const Offset(0, 6),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            letter.arabic,
                                            style: TextStyle(
                                              fontSize: glyphFontSize,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
                                              height: 1.1,
                                              shadows: const [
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
                                    ),
                                    if (isCorrect)
                                      const Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Icon(
                                          Icons.check_circle_rounded,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
          if (_answeredCorrectly) ...[
            SizedBox(height: isCompactHeight ? 12 : 16),
            ElevatedButton.icon(
              key: const ValueKey('quiz_next_button'),
              onPressed: () =>
                  _generateRound(playAudio: true, avoidIndex: _targetIndex),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1CA968),
                foregroundColor: Colors.white,
                elevation: 3,
                minimumSize: const Size(176, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(
                isBangla ? 'পরের প্রশ্ন' : 'Next Letter',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact rounded badge displaying current score or answer streak.
class _StatPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const _StatPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: HorofTheme.primaryBlue.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 6),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: HorofTheme.primaryBlue,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
