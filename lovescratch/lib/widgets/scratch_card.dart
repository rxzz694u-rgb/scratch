import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'scratch_painter.dart';

/// A scratch-card widget. Wrap any [child] (the revealed challenge content)
/// and this overlays a scratchable foil layer on top.
///
/// Calls [onProgress] with a 0.0–1.0 estimate of area scratched, and
/// [onRevealed] once that estimate crosses [revealThreshold].
class ScratchCard extends StatefulWidget {
  final Widget child;
  final List<Color> foilGradient;
  final double revealThreshold;
  final double brushRadius;
  final ValueChanged<double>? onProgress;
  final VoidCallback? onRevealed;

  const ScratchCard({
    super.key,
    required this.child,
    required this.foilGradient,
    this.revealThreshold = 0.55,
    this.brushRadius = 28,
    this.onProgress,
    this.onRevealed,
  });

  @override
  State<ScratchCard> createState() => _ScratchCardState();
}

class _ScratchCardState extends State<ScratchCard>
    with SingleTickerProviderStateMixin {
  final List<Offset> _scratchPoints = [];
  final List<GlitterParticle> _particles = [];
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  Size? _canvasSize;
  bool _revealed = false;
  double _lastEstimate = 0.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.1) return; // skip first frame / hiccups

    if (_particles.isNotEmpty) {
      setState(() {
        for (final p in _particles) {
          p.update(dt);
        }
        _particles.removeWhere((p) => p.isDead);
      });
    }
  }

  void _handlePan(Offset localPosition) {
    if (_revealed || _canvasSize == null) return;

    setState(() {
      _scratchPoints.add(localPosition);
      _particles.addAll(spawnGlitterBurst(localPosition, count: 2));
    });

    // Light haptic tick roughly every few points to simulate scratch texture
    // feedback without overwhelming the haptics engine.
    if (_scratchPoints.length % 6 == 0) {
      HapticFeedback.selectionClick();
    }

    _maybeEstimateReveal();
  }

  /// Cheap reveal estimate: approximate scratched area via a coarse grid
  /// sample instead of per-pixel inspection (which would require capturing
  /// the rendered layer — overkill for a progress heuristic).
  void _maybeEstimateReveal() {
    final size = _canvasSize;
    if (size == null || _scratchPoints.length % 8 != 0) return;

    const gridStep = 16.0;
    int total = 0;
    int covered = 0;
    final r2 = widget.brushRadius * widget.brushRadius;

    for (double gx = 0; gx < size.width; gx += gridStep) {
      for (double gy = 0; gy < size.height; gy += gridStep) {
        total++;
        for (final p in _scratchPoints) {
          final dx = gx - p.dx;
          final dy = gy - p.dy;
          if (dx * dx + dy * dy <= r2) {
            covered++;
            break;
          }
        }
      }
    }

    final estimate = total == 0 ? 0.0 : covered / total;
    _lastEstimate = estimate;
    widget.onProgress?.call(estimate);

    if (!_revealed && estimate >= widget.revealThreshold) {
      _revealed = true;
      HapticFeedback.mediumImpact();
      widget.onRevealed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _canvasSize = Size(constraints.maxWidth, constraints.maxHeight);

        return ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // The revealed content sits underneath the foil.
              widget.child,

              // The scratchable foil + glitter, captured via gestures.
              GestureDetector(
                onPanStart: (details) => _handlePan(details.localPosition),
                onPanUpdate: (details) => _handlePan(details.localPosition),
                child: CustomPaint(
                  size: _canvasSize ?? Size.zero,
                  painter: ScratchPainter(
                    scratchPoints: _scratchPoints,
                    foilGradient: widget.foilGradient,
                    particles: _particles,
                    brushRadius: widget.brushRadius,
                  ),
                ),
              ),

              if (_revealed)
                Positioned(
                  top: 12,
                  right: 12,
                  child: AnimatedOpacity(
                    opacity: _lastEstimate >= widget.revealThreshold ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Convenience: a ready-made foil gradient for "locked / not yet revealed"
/// cards, independent of the active app theme (kept neutral metallic).
const defaultFoilGradient = [
  Color(0xFFB8B8C0),
  Color(0xFF8C8C99),
  Color(0xFFD8D8E0),
];
