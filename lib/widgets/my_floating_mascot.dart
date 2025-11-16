import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';

class MyFloatingMascot extends StatefulWidget {
  final VoidCallback? onTap;
  const MyFloatingMascot({super.key, this.onTap});

  @override
  State<MyFloatingMascot> createState() => _MyFloatingMascotState();
}

class _MyFloatingMascotState extends State<MyFloatingMascot>
    with TickerProviderStateMixin {
  Offset position = const Offset(20, 500); // distance from right
  bool isHidden = false;

  // fixed position for hidden state
  final double hiddenTop = 135;

  late final AnimationController _snapController;
  Animation<double>? _snapAnimation;

  @override
  void initState() {
    super.initState();

    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _snapController.addListener(() {
      setState(() {
        if (_snapAnimation != null) {
          position = Offset(_snapAnimation!.value, position.dy);
        }
      });
    });
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  void _animateToSnap(double targetRight) {
    final distance = (position.dx - targetRight).abs();
    final screenWidth = MediaQuery.of(context).size.width;

    double minOvershoot = 1.5;
    double maxOvershoot = 3.0;
    final t = (distance / screenWidth).clamp(0.0, 1.0);
    final overshoot = minOvershoot + (maxOvershoot - minOvershoot) * t;

    _snapController.stop();

    _snapAnimation =
        Tween<double>(begin: position.dx, end: targetRight).animate(
      CurvedAnimation(
        parent: _snapController,
        curve: BackCurve(overshoot),
      ),
    );

    _snapController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;

    const double fullSize = 110;
    const double hiddenSize = 100;
    final avatarSize = isHidden ? hiddenSize : fullSize;

    double clampY(double dy) =>
        dy.clamp(20.0, screen.height - avatarSize - 80.0);

    return Positioned(
      right: isHidden
          ? position.dx - 35
          : position.dx, // always distance from right
      top: isHidden ? hiddenTop : clampY(position.dy),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: (_) {
          if (_snapController.isAnimating) {
            _snapController.stop();
            _snapAnimation = null;
          }
        },
        onPanUpdate: isHidden
            ? null
            : (details) {
                setState(() {
                  position = Offset(
                    (position.dx - details.delta.dx).clamp(
                        0.0, screen.width - avatarSize), // drag left/right
                    clampY(position.dy + details.delta.dy),
                  );
                });
              },
        onPanEnd: isHidden
            ? null
            : (_) {
                final snapLeft =
                    (screen.width - avatarSize - position.dx + avatarSize / 2) <
                        screen.width / 2;
                final targetRight =
                    snapLeft ? screen.width - avatarSize - 12.0 : 12.0;
                _animateToSnap(targetRight);
              },
        onTap: () {
          if (isHidden) {
            setState(() {
              isHidden = false;
              position = Offset(16, position.dy);
            });
          } else {
            if (widget.onTap != null) widget.onTap!();
          }
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: avatarSize,
              height: avatarSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage(
                    isHidden ? AppString.mascotHidden : AppString.mascotFull,
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            if (!isHidden)
              Positioned(
                right: 3,
                top: -8,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      isHidden = true;
                      position = Offset(0, position.dy);
                    });
                    _animateToSnap(0);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black54,
                    ),
                    child:
                        const Icon(Icons.close, size: 16, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class BackCurve extends Curve {
  final double overshoot;
  const BackCurve(this.overshoot);

  @override
  double transform(double t) {
    final s = overshoot;
    return --t * t * ((s + 1) * t + s) + 1;
  }
}
