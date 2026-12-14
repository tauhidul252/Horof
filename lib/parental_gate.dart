import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_theme.dart';

/// Represents a simple math challenge used for the Google Play Families
/// compliant Parental Gate.
class ParentalChallenge {
  final int left;
  final int right;
  final int addend;

  const ParentalChallenge({
    required this.left,
    required this.right,
    required this.addend,
  });

  factory ParentalChallenge.random([Random? random]) {
    final rng = random ?? Random();
    return ParentalChallenge(
      left: 3 + rng.nextInt(7),
      right: 4 + rng.nextInt(6),
      addend: 2 + rng.nextInt(8),
    );
  }

  int get answer => (left * right) + addend;

  String get prompt => '($left × $right) + $addend = ?';
}

/// Displays a Google Play Families Policy compliant Parental Gate before
/// allowing access to external actions (such as opening the Play Store).
///
/// Returns `true` if the adult user solves the challenge, `false` otherwise.
Future<bool> showParentalGate(
  BuildContext context, {
  required bool isBangla,
  ParentalChallenge? challengeOverride,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => _ParentalGateDialog(
      isBangla: isBangla,
      initialChallenge: challengeOverride ?? ParentalChallenge.random(),
    ),
  );
  return result ?? false;
}

class _ParentalGateDialog extends StatefulWidget {
  final bool isBangla;
  final ParentalChallenge initialChallenge;

  const _ParentalGateDialog({
    required this.isBangla,
    required this.initialChallenge,
  });

  @override
  State<_ParentalGateDialog> createState() => _ParentalGateDialogState();
}

class _ParentalGateDialogState extends State<_ParentalGateDialog> {
  late ParentalChallenge _challenge;
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _challenge = widget.initialChallenge;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _verify() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == _challenge.answer) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _errorText = widget.isBangla
          ? 'সঠিক উত্তর নয়। আবার চেষ্টা করুন।'
          : 'Incorrect answer. Please try again.';
      _controller.clear();
      _challenge = ParentalChallenge.random();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = widget.isBangla;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      title: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: HorofTheme.skyBlue.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: HorofTheme.primaryBlue,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isBangla ? 'অভিভাবক যাচাইকরণ' : 'Parents Only',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: HorofTheme.primaryBlue,
              fontSize: 20,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isBangla
                  ? 'শিশুদের নিরাপদ রাখতে এই অংশটি শুধুমাত্র অভিভাবকদের জন্য। এগিয়ে যেতে নিচের সহজ হিসাবটি সমাধান করুন:'
                  : 'To keep children safe from leaving the app, please solve this quick math check to continue:',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: HorofTheme.softSurfaceTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _challenge.prompt,
                key: const ValueKey('parental_gate_prompt'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: HorofTheme.primaryBlue,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('parental_gate_input'),
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autofocus: true,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                hintText: isBangla ? 'উত্তর লিখুন' : 'Enter answer',
                errorText: _errorText,
                filled: true,
                fillColor: const Color(0xFFF6FBFE),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFBDE3F8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: HorofTheme.primaryBlue,
                    width: 2,
                  ),
                ),
              ),
              onSubmitted: (_) => _verify(),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(minimumSize: const Size(88, 48)),
          child: Text(
            isBangla ? 'বাতিল' : 'Cancel',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
              fontSize: 15,
            ),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          key: const ValueKey('parental_gate_submit'),
          style: ElevatedButton.styleFrom(
            backgroundColor: HorofTheme.primaryBlue,
            foregroundColor: Colors.white,
            minimumSize: const Size(112, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _verify,
          child: Text(
            isBangla ? 'যাচাই করুন' : 'Continue',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
      ],
    );
  }
}
