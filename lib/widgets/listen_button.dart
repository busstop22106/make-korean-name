import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../services/tts_service.dart';
import '../theme.dart';

/// Listen + Slow buttons for a Hangul text, using the device's
/// Korean TTS voice. Speaking state is local; a missing Korean voice
/// reports through [onUnavailable] instead of failing silently.
/// Never throws.
class ListenButtons extends StatefulWidget {
  final String text;
  final VoidCallback? onUnavailable;

  const ListenButtons({
    super.key,
    required this.text,
    this.onUnavailable,
  });

  @override
  State<ListenButtons> createState() => _ListenButtonsState();
}

class _ListenButtonsState extends State<ListenButtons> {
  bool _speakingNormal = false;
  bool _speakingSlow = false;

  Future<void> _toggle({required bool slow}) async {
    final speaking = slow ? _speakingSlow : _speakingNormal;
    if (speaking) {
      await TtsService.stop();
      if (mounted) {
        setState(() {
          _speakingNormal = false;
          _speakingSlow = false;
        });
      }
      return;
    }
    final started = await TtsService.speak(widget.text, slow: slow);
    if (!mounted) return;
    if (!started) {
      widget.onUnavailable?.call();
      return;
    }
    setState(() {
      _speakingNormal = !slow;
      _speakingSlow = slow;
    });
    // Speech length is unknown; reset the icon after a few seconds
    // so it never stays stuck on "stop".
    await Future<void>.delayed(const Duration(seconds: 4));
    if (mounted) {
      setState(() {
        _speakingNormal = false;
        _speakingSlow = false;
      });
    }
  }

  @override
  void dispose() {
    TtsService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: () => _toggle(slow: false),
          icon: Icon(
            _speakingNormal ? Icons.stop : Icons.volume_up,
            size: 18,
          ),
          label: Text(Strings.listenButton),
        ),
        OutlinedButton.icon(
          onPressed: () => _toggle(slow: true),
          icon: Icon(
            _speakingSlow ? Icons.stop : Icons.slow_motion_video,
            size: 18,
          ),
          label: Text(Strings.slowButton),
        ),
      ],
    );
  }
}

/// A single small listen icon button, for dense rows like result
/// cards.
class ListenIconButton extends StatefulWidget {
  final String text;
  final VoidCallback? onUnavailable;

  const ListenIconButton({
    super.key,
    required this.text,
    this.onUnavailable,
  });

  @override
  State<ListenIconButton> createState() => _ListenIconButtonState();
}

class _ListenIconButtonState extends State<ListenIconButton> {
  bool _speaking = false;

  Future<void> _toggle() async {
    if (_speaking) {
      await TtsService.stop();
      if (mounted) setState(() => _speaking = false);
      return;
    }
    final started = await TtsService.speak(widget.text);
    if (!mounted) return;
    if (!started) {
      widget.onUnavailable?.call();
      return;
    }
    setState(() => _speaking = true);
    await Future<void>.delayed(const Duration(seconds: 4));
    if (mounted) setState(() => _speaking = false);
  }

  @override
  void dispose() {
    TtsService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        _speaking ? Icons.stop : Icons.volume_up,
        color: AppTheme.gold,
      ),
      tooltip: Strings.listenButton,
      onPressed: _toggle,
    );
  }
}
