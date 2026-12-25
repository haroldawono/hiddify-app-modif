import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';

/// Bouton de connexion circulaire avec tous les états (déconnecté, connexion,
/// connecté, déconnexion, erreur).
class ZConnectionButton extends StatefulWidget {
  const ZConnectionButton({
    required this.status,
    required this.onPressed,
    required this.connectedDuration,
    required this.text,
    required this.subtext,
    this.size = 220.0,
    super.key,
  });

  final ConnectionStatus status;
  final VoidCallback onPressed;
  final Duration? connectedDuration;
  final String text;
  final String subtext;
  final double size;

  @override
  State<ZConnectionButton> createState() => _ZConnectionButtonState();
}

class _ZConnectionButtonState extends State<ZConnectionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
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

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buttonCircle(),
        const SizedBox(height: 10),
        Text(
          widget.subtext,
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: ZColors.text,
          ),
        ),
      ],
    );
  }

  Widget _buttonCircle() {
    switch (widget.status) {
      case ConnectionStatus.connected:
      case ConnectionStatus.waiting:
      case ConnectionStatus.noAvailableProxies:
      case ConnectionStatus.hotReloading:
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
    return Semantics(
      button: true,
      label: widget.text,
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ZColors.bg1, ZColors.bg2],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: ZColors.accent.withValues(alpha: 0.15),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(child: ZLogoMark(size: widget.size * 0.42)),
        ),
      ),
    );
  }

  Widget _connectingCircle() {
    return Semantics(
      button: true,
      label: widget.text,
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ZColors.bg1,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: ZColors.accent.withValues(alpha: 0.2),
                blurRadius: 40,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipOval(
            child: SizedBox.expand(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: SweepGradient(
                    colors: [ZColors.accent, ZColors.accent2, ZColors.accent],
                  ),
                ),
                child: const IgnorePointer(
                  child: ColoredBox(color: Colors.transparent),
                ),
              ),
            ),
          ).animate().rotate(duration: 2400.milliseconds, curve: Curves.linear),
        ),
      ),
    );
  }

  Widget _connectedCircle() {
    final d = widget.connectedDuration;
    final durationText = d != null
        ? '${d.inHours.toString().padLeft(2, '0')}:${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}'
        : '00:00:00';
    return Semantics(
      button: true,
      label: widget.text,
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
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ZColors.accent, ZColors.accent2],
            ),
            boxShadow: [
              BoxShadow(
                color: ZColors.accent2.withValues(alpha: 0.45),
                blurRadius: 60,
                spreadRadius: 4,
              ),
            ],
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
                      border: Border.all(
                        color: ZColors.accent2.withValues(
                          alpha: 0.25 * (1.0 - wave),
                        ),
                        width: 2,
                      ),
                    ),
                  );
                },
              ),
              const ZLogoMark(size: 90),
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
      button: false,
      label: widget.text,
      child: IgnorePointer(
        child: Opacity(opacity: 0.5, child: _connectedCircle()),
      ),
    );
  }

  Widget _errorCircle() {
    return Semantics(
      button: true,
      label: widget.text,
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ZColors.bg1,
            border: Border.all(color: ZColors.error, width: 6),
            boxShadow: [
              BoxShadow(
                color: ZColors.error.withValues(alpha: 0.3),
                blurRadius: 48,
              ),
            ],
          ),
          child: Center(child: ZLogoMark(size: widget.size * 0.42)),
        ),
      ),
    );
  }
}
