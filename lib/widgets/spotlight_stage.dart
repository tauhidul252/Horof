import 'package:flutter/material.dart';
import '../alphabet_data.dart';
import '../app_theme.dart';

/// Compact interactive spotlight banner above the alphabet grid.
///
/// Guides first-time taps via a welcome prompt, then transitions to show the
/// active letter preview, audio replay, prev/next navigation, and exploration
/// progress across all 30 letters.
class SpotlightStage extends StatelessWidget {
  final int? selectedIndex;
  final bool isPlaying;
  final bool isBangla;
  final int exploredCount;
  final int totalCount;
  final VoidCallback onStartOrReplay;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const SpotlightStage({
    super.key,
    required this.selectedIndex,
    required this.isPlaying,
    required this.isBangla,
    required this.exploredCount,
    required this.totalCount,
    required this.onStartOrReplay,
    required this.onPrevious,
    required this.onNext,
  });

  // -------------------------------------------------------------------------
  // Banner Container & Progress Overview
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final progress = totalCount > 0 ? exploredCount / totalCount : 0.0;
    final letter =
        selectedIndex != null ? arabicAlphabetList[selectedIndex!] : null;
    final cardColor = selectedIndex != null
        ? horofCardColors[selectedIndex! % horofCardColors.length]
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        key: const ValueKey('spotlight_stage'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: HorofTheme.heroGradient,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.45),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: HorofTheme.primaryBlue.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (letter == null)
              _buildWelcomeStage(context)
            else
              _buildActiveLetterStage(context, letter, cardColor!),
            const SizedBox(height: 8),
            _buildProgressBar(progress),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Welcome Prompt (No Letter Selected Yet)
  // -------------------------------------------------------------------------

  Widget _buildWelcomeStage(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.45),
              width: 1.5,
            ),
          ),
          child: const Icon(
            Icons.campaign_rounded,
            color: HorofTheme.sunnyGold,
            size: 24,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isBangla ? 'ট্যাপ করে শিখো!' : 'Tap & Listen!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isBangla
                    ? 'হরফে চাপ দাও বা শুরু করো'
                    : 'Tap a letter or press Start',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.92),
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 132),
          child: ElevatedButton(
            key: const ValueKey('spotlight_start_button'),
            onPressed: onStartOrReplay,
            style: ElevatedButton.styleFrom(
              backgroundColor: HorofTheme.sunnyGold,
              foregroundColor: const Color(0xFF3E2700),
              elevation: 2,
              minimumSize: const Size(76, 38),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow_rounded, size: 18),
                  const SizedBox(width: 2),
                  Text(
                    isBangla ? 'শুরু করো' : 'Start',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Active Letter Preview & Step Controls
  // -------------------------------------------------------------------------

  Widget _buildActiveLetterStage(
    BuildContext context,
    ArabicLetter letter,
    CardColorSet cardColor,
  ) {
    return Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, anim) =>
              ScaleTransition(scale: anim, child: child),
          child: Container(
            key: ValueKey('spotlight_glyph_${selectedIndex!}'),
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cardColor.highlight, cardColor.base],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: cardColor.shadow,
                  offset: const Offset(0, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  letter.arabic,
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          letter.pronunciation(isBangla: isBangla),
                          key: const ValueKey('spotlight_pronunciation'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: HorofTheme.primaryBlue,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (isPlaying)
                    const Icon(
                      Icons.graphic_eq_rounded,
                      color: HorofTheme.sunnyGold,
                      size: 20,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _NavCircleButton(
                    buttonKey: const ValueKey('spotlight_prev_button'),
                    icon: Icons.chevron_left_rounded,
                    tooltip: isBangla ? 'আগের হরফ' : 'Previous letter',
                    onTap: onPrevious,
                  ),
                  ElevatedButton.icon(
                    key: const ValueKey('spotlight_replay_button'),
                    onPressed: onStartOrReplay,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HorofTheme.sunnyGold,
                      foregroundColor: const Color(0xFF3E2700),
                      elevation: 2,
                      minimumSize: const Size(84, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon: const Icon(Icons.campaign_rounded, size: 17),
                    label: Text(
                      isBangla ? 'শুনো' : 'Listen',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  _NavCircleButton(
                    buttonKey: const ValueKey('spotlight_next_button'),
                    icon: Icons.chevron_right_rounded,
                    tooltip: isBangla ? 'পরের হরফ' : 'Next letter',
                    onTap: onNext,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Explored Progress Strip
  // -------------------------------------------------------------------------

  Widget _buildProgressBar(double progress) {
    return Row(
      children: [
        const Icon(
          Icons.star_rounded,
          color: HorofTheme.sunnyGold,
          size: 16,
        ),
        const SizedBox(width: 5),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              isBangla
                  ? 'শেখা হয়েছে: $exploredCount / $totalCount'
                  : 'Explored: $exploredCount / $totalCount',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(
                HorofTheme.sunnyGold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact circular navigation control used for previous/next stepping.
class _NavCircleButton extends StatelessWidget {
  final Key buttonKey;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _NavCircleButton({
    required this.buttonKey,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.24),
        shape: const CircleBorder(),
        child: InkWell(
          key: buttonKey,
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }
}
