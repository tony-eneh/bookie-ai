import 'package:bookie_ai/core/motion/motion.dart';
import 'package:bookie_ai/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Wraps [child] in a themed app, optionally with reduced motion on.
Widget _app(Widget child, {bool reduced = false}) => MaterialApp(
      theme: AppTheme.dark,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: app!,
      ),
      home: Scaffold(body: child),
    );

/// The effective opacity of [finder]: the product of every fade above it.
double _opacityOf(WidgetTester tester, Finder finder) {
  var opacity = 1.0;
  for (final e in tester.element(finder).debugGetDiagnosticChain()) {
    final w = e.widget;
    if (w is Opacity) opacity *= w.opacity;
    if (w is FadeTransition) opacity *= w.opacity.value;
  }
  return opacity;
}

Widget _list(int count) => EntranceGroup(
      child: ListView(
        children: [
          for (var i = 0; i < count; i++)
            Entrance(index: i, child: SizedBox(height: 40, child: Text('item $i'))),
        ],
      ),
    );

void main() {
  test('theme uses the motion page transitions', () {
    final builders = AppTheme.dark.pageTransitionsTheme.builders;
    expect(builders[TargetPlatform.android], isA<MotionPageTransitionsBuilder>());
    expect(const MotionPageTransitionsBuilder().transitionDuration, Motion.base);
  });

  test('tokens and capped stagger', () {
    expect(Motion.fast, const Duration(milliseconds: 150));
    expect(Motion.base, const Duration(milliseconds: 250));
    expect(Motion.slow, const Duration(milliseconds: 400));
    expect(Motion.staggerDelay(2), const Duration(milliseconds: 100));
    expect(Motion.staggerDelay(80), const Duration(milliseconds: 300));
  });

  testWidgets('list entrance starts hidden and completes fully visible',
      (tester) async {
    await tester.pumpWidget(_app(_list(10)));
    expect(find.byType(Animate), findsWidgets);
    expect(_opacityOf(tester, find.text('item 0')), lessThan(1));

    await tester.pumpAndSettle();
    for (var i = 0; i < 10; i++) {
      expect(_opacityOf(tester, find.text('item $i')), 1, reason: 'item $i');
    }
  });

  testWidgets('reduced motion shows the list at once, nothing hidden',
      (tester) async {
    await tester.pumpWidget(_app(_list(10), reduced: true));
    expect(find.byType(Animate), findsNothing);
    for (var i = 0; i < 10; i++) {
      expect(_opacityOf(tester, find.text('item $i')), 1, reason: 'item $i');
    }
  });

  testWidgets('items built after the reveal window just show',
      (tester) async {
    await tester.pumpWidget(_app(_list(3)));
    await tester.pumpAndSettle();
    await tester.pump(EntranceGroup.window);
    // A rebuild with a new item (e.g. after pull-to-refresh) does not animate.
    await tester.pumpWidget(_app(_list(4)));
    expect(_opacityOf(tester, find.text('item 3')), 1);
  });

  testWidgets('MotionSwitcher cross-fades to the new state', (tester) async {
    Widget state(String s) => MotionSwitcher(
          child: Text(s, key: ValueKey(s)),
        );
    await tester.pumpWidget(_app(state('loading')));
    await tester.pumpWidget(_app(state('content')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(_opacityOf(tester, find.text('content')), lessThan(1));
    await tester.pumpAndSettle();
    expect(find.text('loading'), findsNothing);
    expect(_opacityOf(tester, find.text('content')), 1);
  });

  testWidgets('MotionSwitcher swaps instantly under reduced motion',
      (tester) async {
    Widget state(String s) => MotionSwitcher(
          child: Text(s, key: ValueKey(s)),
        );
    await tester.pumpWidget(_app(state('loading'), reduced: true));
    await tester.pumpWidget(_app(state('content'), reduced: true));
    await tester.pump();
    expect(find.text('loading'), findsNothing);
    expect(_opacityOf(tester, find.text('content')), 1);
  });

  testWidgets('Pressable scales down while pressed and runs its tap',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(Center(
      child: Pressable(
        onTap: () => taps++,
        child: const SizedBox(width: 100, height: 60, child: Text('card')),
      ),
    )));
    double scale() => tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

    final gesture = await tester.startGesture(tester.getCenter(find.text('card')));
    await tester.pump();
    expect(scale(), Motion.pressScale);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(scale(), 1);
    expect(taps, 1);
  });

  testWidgets('pushed pages fade in and end fully visible', (tester) async {
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('detail')),
        )),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_opacityOf(tester, find.text('detail')), lessThan(1));
    await tester.pumpAndSettle();
    expect(_opacityOf(tester, find.text('detail')), 1);
  });

  testWidgets('pushed pages show at once under reduced motion',
      (tester) async {
    await tester.pumpWidget(_app(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('detail')),
          )),
          child: const Text('open'),
        ),
      ),
      reduced: true,
    ));
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump();
    expect(_opacityOf(tester, find.text('detail')), 1);
    await tester.pumpAndSettle();
  });

  for (final reduced in [false, true]) {
    testWidgets('tab pages cross-fade (reduced motion: $reduced)',
        (tester) async {
      final router = GoRouter(routes: [
        for (final path in ['/', '/b'])
          GoRoute(
            path: path,
            pageBuilder: (context, state) => motionTabPage(
              key: state.pageKey,
              child: Scaffold(body: Text('tab $path')),
            ),
          ),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(
        routerConfig: router,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: app!,
        ),
      ));
      router.go('/b');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final mid = _opacityOf(tester, find.text('tab /b'));
      expect(mid, reduced ? 1 : lessThan(1));
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, find.text('tab /b')), 1);
    });
  }
}
