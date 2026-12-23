import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:material_ui/material_ui.dart';

/// Style visuel du bouton : le rendu actuel ou le style « Flamme » chaud.
enum ConnectionStyle { classic, flamme }

/// Bouton de connexion circulaire avec tous les états (déconnecté, connexion,
/// connecté, déconnexion, erreur).
class ZConnectionButton extends StatefulWidget {
  const ZConnectionButton({
    required this.status,
    required this.onPressed,
    required this.connectedDuration,
    required this.text,
    required this.subtext,
    this.style = ConnectionStyle.classic,
    this.liveThroughput,
    this.size = 220.0,
    super.key,
  });

  final ConnectionStatus status;
  final VoidCallback onPressed;
  final Duration? connectedDuration;
  final String text;
  final String subtext;
  final ConnectionStyle style;
  final String? liveThroughput;
  final double size;

  @override
  State<ZConnectionButton> createState() => _ZConnectionButtonState();
}

class _ZConnectionButtonState extends State<ZConnectionButton> with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  void _onTap() {
    HapticFeedback.lightImpact();
    widget.onPressed();
  }

  String _displayText() {
    if (widget.style != ConnectionStyle.flamme) return widget.text;
    final active = widget.status == ConnectionStatus.connected || widget.status == ConnectionStatus.disconnecting;
    return active ? 'ARRÊTER' : 'CONNECTER';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buttonCircle(),
        const SizedBox(height: 10),
        Text(
          _displayText(),
          style: const TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w700, color: ZColors.text),
        ),
        if (widget.subtext.isNotEmpty && widget.subtext != _displayText()) ...[
          const SizedBox(height: 2),
          Text(
            widget.subtext,
            style: const TextStyle(fontFamily: 'Sora', fontSize: 14, fontWeight: FontWeight.w500, color: ZColors.textSecondary),
          ),
        ],
        if (widget.liveThroughput != null) ...[
          const SizedBox(height: 2),
          Text(
            widget.liveThroughput!,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: ZColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buttonCircle() {
    switch (widget.status) {
      case ConnectionStatus.connected:
        return _connectedCircle();
      case ConnectionStatus.connecting:
        return _connectingCircle();
      case ConnectionStatus.disconnecting:
        return _disconnectingCircle();
      case ConnectionStatus.error:
        return _errorCircle();
      case ConnectionStatus.disconnected:
        return _disconnectedCircle();
    }
  }

  Widget _disconnectedCircle() {
    final flamme = widget.style == ConnectionStyle.flamme;
    final accent = flamme ? ZColors.flamme1 : Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      label: _displayText(),
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: flamme
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [ZColors.flamme1, ZColors.flamme2],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [ZColors.bg1, ZColors.bg2],
                  ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1.5),
            boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.15), blurRadius: 30, spreadRadius: 2)],
          ),
          child: Center(
            child: Opacity(opacity: 0.92, child: ZLogoMark(size: widget.size * 0.42)),
          ),
        ),
      ),
    );
  }

  Widget _connectingCircle() {
    final flamme = widget.style == ConnectionStyle.flamme;
    final accent = flamme ? ZColors.flamme3 : ZColors.warning;
    final accent2 = flamme ? ZColors.flamme2 : Theme.of(context).colorScheme.secondary;
    return Semantics(
      button: true,
      label: _displayText(),
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ZColors.bg1,
            border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1.5),
            boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.2), blurRadius: 40, spreadRadius: 2)],
          ),
          child: ClipOval(
            child: SizedBox.expand(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: SweepGradient(colors: [accent, accent2, accent])),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const IgnorePointer(child: ColoredBox(color: Colors.transparent)),
                    Opacity(opacity: 0.9, child: ZLogoMark(size: widget.size * 0.42)),
                  ],
                ),
              ),
            ),
          ).animate().rotate(duration: 2400.milliseconds, curve: Curves.linear),
        ),
      ),
    );
  }

  Widget _connectedCircle() {
    final flamme = widget.style == ConnectionStyle.flamme;
    final accent = flamme ? ZColors.flamme1 : ZColors.success;
    final accent2 = flamme ? ZColors.flamme2 : ZColors.connected;
    final d = widget.connectedDuration;
    final durationText = d != null
        ? '${d.inHours.toString().padLeft(2, '0')}:${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}'
        : '00:00:00';
    return Semantics(
      button: true,
      label: _displayText(),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          widget.onPressed();
        },
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [accent, accent2]),
            boxShadow: [BoxShadow(color: accent2.withValues(alpha: 0.45), blurRadius: 60, spreadRadius: 4)],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _waveController,
                builder: (context, child) {
                  final wave = _waveController.value;
                  return Container(
                    width: widget.size * (0.6 + 0.5 * wave),
                    height: widget.size * (0.6 + 0.5 * wave),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: accent2.withValues(alpha: 0.25 * (1.0 - wave)), width: 2),
                    ),
                  );
                },
              ),
              const Opacity(opacity: 0.92, child: ZLogoMark(size: 90)),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      durationText,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: ZColors.text,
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

  Widget _disconnectingCircle() {
    return Semantics(
      button: true,
      label: _displayText(),
      child: GestureDetector(
        onTap: _onTap,
        child: Opacity(opacity: 0.5, child: _connectedCircle()),
      ),
    );
  }

  Widget _errorCircle() {
    return Semantics(
      button: true,
      label: _displayText(),
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ZColors.bg1,
            border: Border.all(color: ZColors.error, width: 6),
            boxShadow: [BoxShadow(color: ZColors.error.withValues(alpha: 0.3), blurRadius: 48)],
          ),
          child: Center(
            child: Opacity(opacity: 0.92, child: ZLogoMark(size: widget.size * 0.42)),
          ),
        ),
      ),
    );
  }
}
