import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

/// Shared motion tokens and helpers. Every animation in the app takes its
/// durations and easing from here so the app moves with one rhythm.
///
/// Rules: animate opacity and transform only, keep it subtle (8 to 12 px,
/// scale 0.98), never delay a core action, and honour the system's reduced
/// motion setting ([MediaQuery.disableAnimationsOf]) by dropping to zero
/// durations with everything visible.
abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  /// The one easing curve for entering and settling motion.
  static const Curve curve = Curves.easeOutCubic;

  /// Entrance: fade in while sliding up this many logical pixels.
  static const double entranceOffset = 10;

  /// List stagger: 50 ms per item, capped at 6 steps so long lists never crawl.
  static const Duration staggerStep = Duration(milliseconds: 50);
  static const int maxStaggerSteps = 6;

  /// Press feedback scale for tappable cards and buttons.
  static const double pressScale = 0.98;

  /// True when the user asked the system to reduce or disable animations.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or zero under reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// Delay for the item at [index] in a staggered list.
  static Duration staggerDelay(int index) =>
      staggerStep * index.clamp(0, maxStaggerSteps);

  /// Bottom sheet open/close timing (none under reduced motion).
  static AnimationStyle sheet(BuildContext context) => reduced(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: base, reverseDuration: fast, curve: curve);

  /// Dialog open/close timing (none under reduced motion).
  static AnimationStyle dialog(BuildContext context) => reduced(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: base, reverseDuration: fast, curve: curve);
}

/// Route transition used app-wide through [ThemeData.pageTransitionsTheme]:
/// the new page fades in and settles up from [Motion.entranceOffset] px.
class MotionPageTransitionsBuilder extends PageTransitionsBuilder {
  const MotionPageTransitionsBuilder();

  @override
  Duration get transitionDuration => Motion.base;

  @override
  Duration get reverseTransitionDuration => Motion.fast;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) return child;
    return _FadeSlide(animation: animation, child: child);
  }
}

/// The app's page transitions: the motion builder everywhere except iOS,
/// which keeps its native swipe-back transition.
const motionPageTransitionsTheme = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: MotionPageTransitionsBuilder(),
    TargetPlatform.fuchsia: MotionPageTransitionsBuilder(),
    TargetPlatform.linux: MotionPageTransitionsBuilder(),
    TargetPlatform.macOS: MotionPageTransitionsBuilder(),
    TargetPlatform.windows: MotionPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
  },
);

class _FadeSlide extends StatelessWidget {
  const _FadeSlide({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Motion.curve,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: AnimatedBuilder(
        animation: curved,
        child: child,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, Motion.entranceOffset * (1 - curved.value)),
          child: child,
        ),
      ),
    );
  }
}

/// go_router page for bottom-tab destinations: a quick cross-fade instead of
/// a push, so switching tabs feels like swapping content, not navigating.
CustomTransitionPage<void> motionTabPage({
  required LocalKey key,
  required Widget child,
}) =>
    CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: Motion.base,
      reverseTransitionDuration: Motion.fast,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (Motion.reduced(context)) return child;
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Motion.curve),
          child: child,
        );
      },
    );

/// Fades and slides [child] in once when it first builds.
///
/// [index] staggers items in a list (capped, see [Motion.staggerDelay]).
/// Inside an [EntranceGroup], items built after the group's first reveal
/// (scrolling back up, pull-to-refresh) just show, so lists never replay.
/// The decision is taken once per element, so later rebuilds never change
/// the tree shape (and never reset the child's state).
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.index = 0,
    this.enabled = true,
  });

  final Widget child;
  final int index;

  /// Set false to show [child] without animating (e.g. old chat messages).
  final bool enabled;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> {
  bool? _animate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate ??= widget.enabled &&
        !Motion.reduced(context) &&
        (context.findAncestorStateOfType<EntranceGroupState>()?.revealing ??
            true);
  }

  @override
  Widget build(BuildContext context) {
    if (_animate != true) return widget.child;
    return widget.child
        .animate(delay: Motion.staggerDelay(widget.index))
        .fadeIn(duration: Motion.base, curve: Motion.curve)
        .moveY(
          begin: Motion.entranceOffset,
          end: 0,
          duration: Motion.base,
          curve: Motion.curve,
        );
  }
}

/// Scopes a list's entrance: [Entrance] children animate only during the
/// first reveal window after this group appears.
class EntranceGroup extends StatefulWidget {
  const EntranceGroup({super.key, required this.child});

  final Widget child;

  /// Long enough for the last capped stagger step to start.
  static final Duration window =
      Motion.staggerStep * Motion.maxStaggerSteps + Motion.slow;

  @override
  State<EntranceGroup> createState() => EntranceGroupState();
}

class EntranceGroupState extends State<EntranceGroup> {
  Timer? _timer;
  bool _revealing = true;

  bool get revealing => _revealing;

  @override
  void initState() {
    super.initState();
    _timer = Timer(EntranceGroup.window, () => _revealing = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Cross-fades between states (loading -> content, empty, error, tabs).
/// Give each state's child its own key so the switch is detected.
class MotionSwitcher extends StatelessWidget {
  const MotionSwitcher({
    super.key,
    required this.child,
    this.duration = Motion.base,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : duration,
      reverseDuration: reduced ? Duration.zero : Motion.fast,
      switchInCurve: Motion.curve,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (child, animation) =>
          _SwitchTransition(animation: animation, child: child),
      child: child,
    );
  }
}

class _SwitchTransition extends AnimatedWidget {
  const _SwitchTransition({required Animation<double> animation, this.child})
      : super(listenable: animation);

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final animation = listenable as Animation<double>;
    // A fading-out state must stop catching taps at once.
    return IgnorePointer(
      ignoring: animation.status == AnimationStatus.reverse,
      child: Opacity(opacity: animation.value, child: child),
    );
  }
}

/// Press feedback: scales [child] to [scale] while a finger is down.
///
/// Uses a raw [Listener], so it never competes with the child's own tap
/// handling (InkWell, GestureDetector); a drag past touch slop releases it so
/// cards don't stay shrunk while the list scrolls.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.scale = Motion.pressScale,
    this.enabled = true,
  });

  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;
  Offset? _down;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Listener(
      onPointerDown: (e) {
        _down = e.position;
        _set(true);
      },
      onPointerMove: (e) {
        if (_down != null && (e.position - _down!).distance > kTouchSlop) {
          _set(false);
        }
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: Motion.of(context, Motion.fast),
        curve: Motion.curve,
        child: widget.child,
      ),
    );
  }
}

/// A tappable card: press feedback plus a tap handler.
class Pressable extends StatelessWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = Motion.pressScale,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: scale,
      enabled: onTap != null || onLongPress != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: child,
      ),
    );
  }
}

/// A [Hero] that flies between differently sized list and detail views
/// (e.g. a 64 px goal ring into the 180 px one) without text overflowing:
/// the flight shows the destination scaled to fit. Give it a child with an
/// intrinsic size (a fixed box or a text), not an infinitely wide one.
class MotionHero extends StatelessWidget {
  const MotionHero({super.key, required this.tag, required this.child});

  final Object tag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) {
      return Material(type: MaterialType.transparency, child: child);
    }
    return Hero(
      tag: tag,
      flightShuttleBuilder: (context, animation, direction, from, to) {
        final target = (direction == HeroFlightDirection.push ? to : from)
            .widget as Hero;
        return Material(
          type: MaterialType.transparency,
          child: FittedBox(fit: BoxFit.contain, child: target.child),
        );
      },
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
