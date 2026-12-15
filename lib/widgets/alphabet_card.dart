import 'package:flutter/material.dart';
import '../app_theme.dart';

/// Interactive 3D glossy card representing a single Arabic alphabet letter.
///
/// Displays tactile press feedback, active playback pulse, and an explored
/// star indicator once the letter has been tapped.
class AlphabetCard extends StatefulWidget {
  final int index;
  final String alphabet;
  final String pronunciation;
  final bool isPlaying;
  final bool isSelected;
  final bool isExplored;
  final CardColorSet colorSet;
  final VoidCallback onTap;

  const AlphabetCard({
    super.key,
    required this.index,
    required this.alphabet,
    required this.pronunciation,
    required this.isPlaying,
    required this.isSelected,
    required this.isExplored,
    required this.colorSet,
    required this.onTap,
  });

  @override
  State<AlphabetCard> createState() => _AlphabetCardState();
}

class _AlphabetCardState extends State<AlphabetCard> {
  bool _isPressed = false;

  // -------------------------------------------------------------------------
  // Gesture & Press Feedback
  // -------------------------------------------------------------------------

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

  // -------------------------------------------------------------------------
  // Card Surface & Glossy Content
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isActive = _isPressed || widget.isPlaying;
    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: '${widget.alphabet}, ${widget.pronunciation}',
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: AnimatedScale(
          scale: _isPressed ? 0.94 : (widget.isPlaying ? 1.04 : 1.0),
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            margin: EdgeInsets.only(top: _isPressed ? 6.0 : 0.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [widget.colorSet.highlight, widget.colorSet.base],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: widget.isPlaying
                    ? Colors.white
                    : widget.isSelected
                        ? Colors.white.withValues(alpha: 0.9)
                        : Colors.white.withValues(alpha: 0.5),
                width: widget.isPlaying ? 3.5 : 2.5,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: widget.colorSet.shadow,
                        offset: const Offset(0, 3),
                        blurRadius: 0,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: widget.colorSet.shadow,
                        offset: const Offset(0, 8),
                        blurRadius: 0,
                      ),
                      BoxShadow(
                        color: widget.colorSet.shadow.withValues(alpha: 0.22),
                        offset: const Offset(0, 10),
                        blurRadius: 12,
                      ),
                    ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: Stack(
                children: [
                  Positioned(
                    top: -18,
                    left: -12,
                    right: -12,
                    height: 46,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.34),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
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
                          child: Center(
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
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: widget.colorSet.shadow,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.isPlaying)
                    _buildCornerBadge(
                      icon: Icons.volume_up_rounded,
                      iconColor: widget.colorSet.shadow,
                    )
                  else if (widget.isExplored)
                    _buildCornerBadge(
                      icon: Icons.star_rounded,
                      iconColor: HorofTheme.sunnyGold,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Corner Status Badges
  // -------------------------------------------------------------------------

  Widget _buildCornerBadge({
    required IconData icon,
    required Color iconColor,
  }) {
    return Positioned(
      top: 7,
      right: 7,
      child: Container(
        padding: const EdgeInsets.all(3.5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: 14),
      ),
    );
  }
}
