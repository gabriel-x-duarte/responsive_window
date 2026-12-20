import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_window/responsive_window.dart';

import '../example/main.dart' as example;

void main() {
  ResponsiveWindowData dataForWidth(
    double width, {
    double height = 600,
    ResponsiveWindowBreakpoints breakpoints =
        ResponsiveWindowBreakpoints.material3,
  }) {
    return ResponsiveWindowData(
      width: width,
      height: height,
      breakpoints: breakpoints,
    );
  }

  Widget testDirectionality({
    required Widget child,
  }) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: child,
    );
  }

  Widget constrainedResponsiveWindow({
    required double width,
    required double height,
    required Widget child,
    ResponsiveWindowBreakpoints breakpoints =
        ResponsiveWindowBreakpoints.material3,
  }) {
    return testDirectionality(
      child: Center(
        child: SizedBox(
          width: width,
          height: height,
          child: ResponsiveWindow(
            breakpoints: breakpoints,
            child: child,
          ),
        ),
      ),
    );
  }

  group('ResponsiveWindowBreakpoints', () {
    test(
      'exposes Material Design 3 default breakpoints',
      () {
        expect(ResponsiveWindowBreakpoints.material3.compact, 600);
        expect(ResponsiveWindowBreakpoints.material3.medium, 840);
        expect(ResponsiveWindowBreakpoints.material3.expanded, 1200);
        expect(ResponsiveWindowBreakpoints.material3.large, 1600);
      },
    );

    test(
      'classifies widths using inclusive lower bounds and exclusive upper bounds',
      () {
        expect(
          ResponsiveWindowBreakpoints.material3.categoryForWidth(599.99),
          ResponsiveWindowCategory.compact,
        );

        expect(
          ResponsiveWindowBreakpoints.material3.categoryForWidth(600),
          ResponsiveWindowCategory.medium,
        );

        expect(
          ResponsiveWindowBreakpoints.material3.categoryForWidth(840),
          ResponsiveWindowCategory.expanded,
        );

        expect(
          ResponsiveWindowBreakpoints.material3.categoryForWidth(1200),
          ResponsiveWindowCategory.large,
        );

        expect(
          ResponsiveWindowBreakpoints.material3.categoryForWidth(1600),
          ResponsiveWindowCategory.extraLarge,
        );
      },
    );

    test(
      'classifies widths using custom breakpoints',
      () {
        const ResponsiveWindowBreakpoints breakpoints =
            ResponsiveWindowBreakpoints(
          compact: 640,
          medium: 900,
          expanded: 1280,
          large: 1680,
        );

        expect(
          breakpoints.categoryForWidth(639.99),
          ResponsiveWindowCategory.compact,
        );

        expect(
          breakpoints.categoryForWidth(640),
          ResponsiveWindowCategory.medium,
        );

        expect(
          breakpoints.categoryForWidth(900),
          ResponsiveWindowCategory.expanded,
        );

        expect(
          breakpoints.categoryForWidth(1280),
          ResponsiveWindowCategory.large,
        );

        expect(
          breakpoints.categoryForWidth(1680),
          ResponsiveWindowCategory.extraLarge,
        );
      },
    );

    test(
      'supports value equality',
      () {
        // ignore: prefer_const_constructors
        final ResponsiveWindowBreakpoints first = ResponsiveWindowBreakpoints(
          compact: 600,
          medium: 840,
          expanded: 1200,
          large: 1600,
        );

        // ignore: prefer_const_constructors
        final ResponsiveWindowBreakpoints second = ResponsiveWindowBreakpoints(
          compact: 600,
          medium: 840,
          expanded: 1200,
          large: 1600,
        );

        const ResponsiveWindowBreakpoints third = ResponsiveWindowBreakpoints(
          compact: 640,
          medium: 900,
          expanded: 1280,
          large: 1680,
        );

        expect(identical(first, second), isFalse);
        expect(first, second);
        expect(first.hashCode, second.hashCode);
        expect(first, isNot(third));
      },
    );

    test(
      'returns a debug-friendly string representation',
      () {
        expect(
          ResponsiveWindowBreakpoints.material3.toString(),
          'ResponsiveWindowBreakpoints('
          'compact: ${600.0}, medium: ${840.0}, '
          'expanded: ${1200.0}, large: ${1600.0})',
        );
      },
    );

    test(
      'asserts when breakpoints are not finite',
      () {
        expect(
          () => ResponsiveWindowBreakpoints(
            compact: 600,
            medium: 840,
            expanded: 1200,
            large: double.infinity,
          ),
          throwsAssertionError,
        );
      },
    );

    test(
      'asserts when compact breakpoint is not greater than 0',
      () {
        expect(
          () => ResponsiveWindowBreakpoints(
            compact: 0,
            medium: 840,
            expanded: 1200,
            large: 1600,
          ),
          throwsAssertionError,
        );
      },
    );

    test(
      'asserts when breakpoints are not ordered',
      () {
        expect(
          () => ResponsiveWindowBreakpoints(
            compact: 840,
            medium: 600,
            expanded: 1200,
            large: 1600,
          ),
          throwsAssertionError,
        );
      },
    );

    test(
      'rejects equal adjacent breakpoints and non-finite boundaries',
      () {
        void check(List<double> limits) {
          expect(
            () => ResponsiveWindowBreakpoints(
              compact: limits[0],
              medium: limits[1],
              expanded: limits[2],
              large: limits[3],
            ),
            throwsAssertionError,
            reason: 'limits=$limits',
          );
        }

        const defaults = <double>[600, 840, 1200, 1600];
        for (int i = 0; i < defaults.length; i++) {
          if (i > 0) {
            check(List.of(defaults)..[i] = defaults[i - 1]);
          }
          for (final invalid in const [
            double.nan,
            double.negativeInfinity,
            double.infinity,
          ]) {
            check(List.of(defaults)..[i] = invalid);
          }
        }
      },
    );
  });

  group('ResponsiveWindowBreakpoints.validated', () {
    const names = ['compact', 'medium', 'expanded', 'large'];
    const defaults = [600.0, 840.0, 1200.0, 1600.0];

    ResponsiveWindowBreakpoints validate(List<double> bounds) {
      return ResponsiveWindowBreakpoints.validated(
        compact: bounds[0],
        medium: bounds[1],
        expanded: bounds[2],
        large: bounds[3],
      );
    }

    test('matches the const Material 3 preset by value', () {
      const preset = ResponsiveWindowBreakpoints.material3;
      final validated = validate(defaults);
      expect(validated, preset);
      expect(validated.hashCode, preset.hashCode);
    });

    for (int i = 0; i < names.length; i++) {
      final index = i;
      final name = names[index];
      for (final invalid in <double>[
        0,
        -1,
        double.nan,
        double.infinity,
        double.negativeInfinity,
        if (index > 0) defaults[index - 1],
        if (index > 0) defaults[index - 1] - 0.5,
      ]) {
        test('rejects $name = $invalid and identifies the bound', () {
          final bounds = List<double>.of(defaults)..[index] = invalid;
          expect(
            () => validate(bounds),
            throwsA(
              isA<ArgumentError>().having((e) => e.name, 'name', name).having(
                    (e) => e.invalidValue,
                    'invalidValue',
                    invalid.isNaN
                        ? predicate<double>((value) => value.isNaN)
                        : equals(invalid),
                  ),
            ),
          );
        });
      }
    }

    test('reports the first invalid bound when several are invalid', () {
      expect(
        () => validate([640, 640, double.nan, -1]),
        throwsA(isA<ArgumentError>().having((e) => e.name, 'name', 'medium')),
      );
    });

    test('keeps fractional boundaries and interpolation points', () {
      final bounds = validate([640.5, 900.5, 1280.5, 1680.5]);
      expect(bounds.categoryForWidth(640.49), ResponsiveWindowCategory.compact);
      expect(bounds.categoryForWidth(640.5), ResponsiveWindowCategory.medium);
      expect(bounds.categoryForWidth(900.5), ResponsiveWindowCategory.expanded);
      expect(bounds.categoryForWidth(1280.5), ResponsiveWindowCategory.large);
      expect(
        bounds.categoryForWidth(1680.5),
        ResponsiveWindowCategory.extraLarge,
      );

      const padding = ResponsiveWindowValue<int>(
        compact: 12,
        medium: 16,
        expanded: 24,
      );
      final data = ResponsiveWindowData(
        width: 770.5,
        height: 600,
        breakpoints: bounds,
      );
      expect(padding.interpolateWith(data), 20.0);
    });

    testWidgets(
      'a rejected update leaves the previous breakpoint configuration active',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final counter = _DependencyCounter();
        await _pumpHarness(
          tester,
          key: key,
          width: 620,
          height: 400,
          child: _DependencyProbe(
            counter: counter,
            read: (context) => context.windowCategory,
          ),
        );
        expect(counter.value, ResponsiveWindowCategory.medium);

        void apply(List<double> bounds) {
          key.currentState!.update(breakpoints: validate(bounds));
        }

        apply([640, 900, 1280, 1680]);
        await tester.pump();
        expect(counter.value, ResponsiveWindowCategory.compact);
        expect(counter.changes, 2);

        // Validation throws before the app can replace the active bounds.
        expect(() => apply([640, 640, 1280, 1680]), throwsArgumentError);
        await tester.pump();
        expect(counter.value, ResponsiveWindowCategory.compact);
        expect(counter.changes, 2);
      },
    );
  });

  group('ResponsiveWindowCategory comparisons', () {
    // Define the public order independently of the enum's implementation.
    const ordered = <ResponsiveWindowCategory>[
      ResponsiveWindowCategory.compact,
      ResponsiveWindowCategory.medium,
      ResponsiveWindowCategory.expanded,
      ResponsiveWindowCategory.large,
      ResponsiveWindowCategory.extraLarge,
    ];
    const widths = <double>[0, 600, 840, 1200, 1600];

    test(
      'isAtLeast and isAtMost include equality for every category pair',
      () {
        expect(ResponsiveWindowCategory.values, ordered);
        for (int i = 0; i < ordered.length; i++) {
          final category = ordered[i];
          final data = dataForWidth(widths[i]);
          expect(data.category, category);

          for (int j = 0; j < ordered.length; j++) {
            final limit = ordered[j];
            final reason = 'category=$category, limit=$limit';
            expect(category.isAtLeast(limit), i >= j, reason: reason);
            expect(category.isAtMost(limit), i <= j, reason: reason);
            expect(data.isAtLeast(limit), i >= j, reason: reason);
            expect(data.isAtMost(limit), i <= j, reason: reason);
          }
        }
      },
    );

    test(
      'isBetween includes both endpoints and rejects reversed ranges',
      () {
        for (int i = 0; i < ordered.length; i++) {
          final category = ordered[i];
          final data = dataForWidth(widths[i]);
          for (int first = 0; first < ordered.length; first++) {
            for (int last = 0; last < ordered.length; last++) {
              final min = ordered[first];
              final max = ordered[last];
              final expected = first <= i && i <= last;
              final reason = 'category=$category, range=[$min, $max]';

              expect(category.isBetween(min, max), expected, reason: reason);
              expect(data.isBetween(min, max), expected, reason: reason);
            }
          }
        }
      },
    );

    test(
      'fractional custom boundaries select exactly one width helper',
      () {
        const limits = ResponsiveWindowBreakpoints(
          compact: 500.25,
          medium: 800.5,
          expanded: 1150.75,
          large: 1500.125,
        );
        const boundaries = <double>[500.25, 800.5, 1150.75, 1500.125];

        for (int i = 0; i < boundaries.length; i++) {
          for (final offset in const [-0.001, 0.0, 0.001]) {
            final width = boundaries[i] + offset;
            final data = dataForWidth(width, breakpoints: limits);
            final expected = ordered[offset < 0 ? i : i + 1];

            expect(data.category, expected, reason: 'width=$width');
            expect(
              [
                if (data.isCompact) ResponsiveWindowCategory.compact,
                if (data.isMedium) ResponsiveWindowCategory.medium,
                if (data.isExpanded) ResponsiveWindowCategory.expanded,
                if (data.isLarge) ResponsiveWindowCategory.large,
                if (data.isExtraLarge) ResponsiveWindowCategory.extraLarge,
              ],
              [expected],
              reason: 'width=$width',
            );
          }
        }
      },
    );
  });

  group('ResponsiveWindowData', () {
    test(
      'returns the current app window size as a Flutter Size',
      () {
        final ResponsiveWindowData data = dataForWidth(800, height: 480);

        expect(data.size, const Size(800, 480));
      },
    );

    test(
      'identifies landscape aspect',
      () {
        final ResponsiveWindowData data = dataForWidth(800, height: 480);

        expect(data.aspect, ResponsiveWindowAspect.landscape);
        expect(data.isLandscape, isTrue);
        expect(data.isPortrait, isFalse);
        expect(data.isSquare, isFalse);
      },
    );

    test(
      'identifies portrait aspect',
      () {
        final ResponsiveWindowData data = dataForWidth(480, height: 800);

        expect(data.aspect, ResponsiveWindowAspect.portrait);
        expect(data.isLandscape, isFalse);
        expect(data.isPortrait, isTrue);
        expect(data.isSquare, isFalse);
      },
    );

    test(
      'identifies square aspect',
      () {
        final ResponsiveWindowData data = dataForWidth(600, height: 600);

        expect(data.aspect, ResponsiveWindowAspect.square);
        expect(data.isLandscape, isFalse);
        expect(data.isPortrait, isFalse);
        expect(data.isSquare, isTrue);
      },
    );

    test(
      'exposes the configured breakpoints',
      () {
        const ResponsiveWindowBreakpoints breakpoints =
            ResponsiveWindowBreakpoints(
          compact: 640,
          medium: 900,
          expanded: 1280,
          large: 1680,
        );

        final ResponsiveWindowData data = dataForWidth(
          920,
          breakpoints: breakpoints,
        );

        expect(data.breakpoints, breakpoints);
        expect(data.compactBreakpoint, 640);
        expect(data.mediumBreakpoint, 900);
        expect(data.expandedBreakpoint, 1280);
        expect(data.largeBreakpoint, 1680);
      },
    );

    test(
      'classifies compact widths',
      () {
        final ResponsiveWindowData data = dataForWidth(599.99);

        expect(data.category, ResponsiveWindowCategory.compact);
        expect(data.isCompact, isTrue);
        expect(data.isMedium, isFalse);
        expect(data.isExpanded, isFalse);
        expect(data.isLarge, isFalse);
        expect(data.isExtraLarge, isFalse);
      },
    );

    test(
      'classifies medium widths',
      () {
        final ResponsiveWindowData data = dataForWidth(600);

        expect(data.category, ResponsiveWindowCategory.medium);
        expect(data.isCompact, isFalse);
        expect(data.isMedium, isTrue);
        expect(data.isExpanded, isFalse);
        expect(data.isLarge, isFalse);
        expect(data.isExtraLarge, isFalse);
      },
    );

    test(
      'classifies expanded widths',
      () {
        final ResponsiveWindowData data = dataForWidth(840);

        expect(data.category, ResponsiveWindowCategory.expanded);
        expect(data.isCompact, isFalse);
        expect(data.isMedium, isFalse);
        expect(data.isExpanded, isTrue);
        expect(data.isLarge, isFalse);
        expect(data.isExtraLarge, isFalse);
      },
    );

    test(
      'classifies large widths',
      () {
        final ResponsiveWindowData data = dataForWidth(1200);

        expect(data.category, ResponsiveWindowCategory.large);
        expect(data.isCompact, isFalse);
        expect(data.isMedium, isFalse);
        expect(data.isExpanded, isFalse);
        expect(data.isLarge, isTrue);
        expect(data.isExtraLarge, isFalse);
      },
    );

    test(
      'classifies extra-large widths',
      () {
        final ResponsiveWindowData data = dataForWidth(1600);

        expect(data.category, ResponsiveWindowCategory.extraLarge);
        expect(data.isCompact, isFalse);
        expect(data.isMedium, isFalse);
        expect(data.isExpanded, isFalse);
        expect(data.isLarge, isFalse);
        expect(data.isExtraLarge, isTrue);
      },
    );

    test(
      'classifies widths using custom breakpoints',
      () {
        final ResponsiveWindowData data = dataForWidth(
          920,
          breakpoints: const ResponsiveWindowBreakpoints(
            compact: 640,
            medium: 900,
            expanded: 1280,
            large: 1680,
          ),
        );

        expect(data.category, ResponsiveWindowCategory.expanded);
        expect(data.isExpanded, isTrue);
      },
    );

    test(
      'uses inclusive lower bounds and exclusive upper bounds',
      () {
        expect(
          dataForWidth(600).category,
          ResponsiveWindowCategory.medium,
        );

        expect(
          dataForWidth(840).category,
          ResponsiveWindowCategory.expanded,
        );

        expect(
          dataForWidth(1200).category,
          ResponsiveWindowCategory.large,
        );

        expect(
          dataForWidth(1600).category,
          ResponsiveWindowCategory.extraLarge,
        );
      },
    );

    test(
      'compares whether category is at least another category',
      () {
        final ResponsiveWindowData data = dataForWidth(840);

        expect(data.category, ResponsiveWindowCategory.expanded);

        expect(data.isAtLeast(ResponsiveWindowCategory.compact), isTrue);
        expect(data.isAtLeast(ResponsiveWindowCategory.medium), isTrue);
        expect(data.isAtLeast(ResponsiveWindowCategory.expanded), isTrue);
        expect(data.isAtLeast(ResponsiveWindowCategory.large), isFalse);
        expect(data.isAtLeast(ResponsiveWindowCategory.extraLarge), isFalse);
      },
    );

    test(
      'compares whether category is at most another category',
      () {
        final ResponsiveWindowData data = dataForWidth(840);

        expect(data.category, ResponsiveWindowCategory.expanded);

        expect(data.isAtMost(ResponsiveWindowCategory.compact), isFalse);
        expect(data.isAtMost(ResponsiveWindowCategory.medium), isFalse);
        expect(data.isAtMost(ResponsiveWindowCategory.expanded), isTrue);
        expect(data.isAtMost(ResponsiveWindowCategory.large), isTrue);
        expect(data.isAtMost(ResponsiveWindowCategory.extraLarge), isTrue);
      },
    );

    test(
      'supports value equality',
      () {
        final ResponsiveWindowData first = dataForWidth(800, height: 480);
        final ResponsiveWindowData second = dataForWidth(800, height: 480);
        final ResponsiveWindowData third = dataForWidth(801, height: 480);

        expect(first, second);
        expect(first.hashCode, second.hashCode);
        expect(first, isNot(third));
      },
    );

    test(
      'includes breakpoints in value equality',
      () {
        final ResponsiveWindowData first = dataForWidth(
          800,
          breakpoints: const ResponsiveWindowBreakpoints(
            compact: 600,
            medium: 840,
            expanded: 1200,
            large: 1600,
          ),
        );

        final ResponsiveWindowData second = dataForWidth(
          800,
          breakpoints: const ResponsiveWindowBreakpoints(
            compact: 600,
            medium: 840,
            expanded: 1200,
            large: 1600,
          ),
        );

        final ResponsiveWindowData third = dataForWidth(
          800,
          breakpoints: const ResponsiveWindowBreakpoints(
            compact: 640,
            medium: 900,
            expanded: 1280,
            large: 1680,
          ),
        );

        expect(first, second);
        expect(first.hashCode, second.hashCode);
        expect(first, isNot(third));
      },
    );

    test(
      'returns a debug-friendly string representation',
      () {
        final ResponsiveWindowData data = dataForWidth(840);

        expect(
          data.toString(),
          'ResponsiveWindowData(width: ${840.0}, height: ${600.0}, '
          'category: ResponsiveWindowCategory.expanded, '
          'aspect: ResponsiveWindowAspect.landscape, '
          'breakpoints: ${ResponsiveWindowBreakpoints.material3})',
        );
      },
    );
  });

  group('ResponsiveWindow', () {
    testWidgets(
      'reports a FlutterError when height is unbounded',
      (tester) async {
        await tester.pumpWidget(
          testDirectionality(
            child: const SingleChildScrollView(
              child: ResponsiveWindow(
                child: SizedBox(),
              ),
            ),
          ),
        );

        expect(
          tester.takeException(),
          isA<FlutterError>().having(
            (error) => error.toString(),
            'message',
            contains('requires bounded width and height constraints'),
          ),
        );
      },
    );

    testWidgets(
      'reports a FlutterError when width is unbounded',
      (tester) async {
        await tester.pumpWidget(
          testDirectionality(
            child: const SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ResponsiveWindow(
                child: SizedBox(),
              ),
            ),
          ),
        );

        expect(
          tester.takeException(),
          isA<FlutterError>().having(
            (error) => error.toString(),
            'message',
            contains('requires bounded width and height constraints'),
          ),
        );
      },
    );

    testWidgets(
      'provides window data to the widget subtree',
      (tester) async {
        late ResponsiveWindowData windowData;

        await tester.pumpWidget(
          constrainedResponsiveWindow(
            width: 700,
            height: 500,
            child: Builder(
              builder: (context) {
                windowData = context.windowData;

                return const SizedBox();
              },
            ),
          ),
        );

        expect(windowData.width, 700);
        expect(windowData.height, 500);
        expect(windowData.size, const Size(700, 500));
        expect(windowData.aspect, ResponsiveWindowAspect.landscape);
        expect(windowData.isLandscape, isTrue);
        expect(windowData.isPortrait, isFalse);
        expect(windowData.isSquare, isFalse);
        expect(windowData.breakpoints, ResponsiveWindowBreakpoints.material3);
        expect(windowData.category, ResponsiveWindowCategory.medium);
      },
    );

    testWidgets(
      'uses custom breakpoints from ResponsiveWindow',
      (tester) async {
        const ResponsiveWindowBreakpoints breakpoints =
            ResponsiveWindowBreakpoints(
          compact: 640,
          medium: 900,
          expanded: 1280,
          large: 1680,
        );

        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1000, 600);

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        late ResponsiveWindowData windowData;

        await tester.pumpWidget(
          testDirectionality(
            child: Center(
              child: SizedBox(
                width: 920,
                height: 500,
                child: ResponsiveWindow(
                  breakpoints: breakpoints,
                  child: Builder(
                    builder: (context) {
                      windowData = context.windowData;

                      return const SizedBox();
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        expect(windowData.width, 920);
        expect(windowData.height, 500);
        expect(windowData.breakpoints, breakpoints);
        expect(windowData.compactBreakpoint, 640);
        expect(windowData.mediumBreakpoint, 900);
        expect(windowData.expandedBreakpoint, 1280);
        expect(windowData.largeBreakpoint, 1680);
        expect(windowData.category, ResponsiveWindowCategory.expanded);
        expect(windowData.aspect, ResponsiveWindowAspect.landscape);
      },
    );

    testWidgets(
      'maybeOf returns null when no ResponsiveWindow exists above',
      (tester) async {
        late ResponsiveWindowData? windowData;

        await tester.pumpWidget(
          Builder(
            builder: (context) {
              windowData = ResponsiveWindow.maybeOf(context);

              return const SizedBox();
            },
          ),
        );

        expect(windowData, isNull);
      },
    );

    testWidgets(
      'of throws FlutterError when no ResponsiveWindow exists above',
      (tester) async {
        await tester.pumpWidget(
          Builder(
            builder: (context) {
              expect(
                () => ResponsiveWindow.of(context),
                throwsA(isA<FlutterError>()),
              );

              return const SizedBox();
            },
          ),
        );
      },
    );

    testWidgets(
      'maybeWindowData returns null when no ResponsiveWindow exists',
      (tester) async {
        late ResponsiveWindowData? windowData;

        await tester.pumpWidget(
          Builder(
            builder: (context) {
              windowData = context.maybeWindowData;

              return const SizedBox();
            },
          ),
        );

        expect(windowData, isNull);
      },
    );

    testWidgets(
      'context.windowData returns the nearest ResponsiveWindowData',
      (tester) async {
        late ResponsiveWindowData windowData;

        await tester.pumpWidget(
          constrainedResponsiveWindow(
            width: 500,
            height: 400,
            child: Builder(
              builder: (context) {
                windowData = context.windowData;

                return const SizedBox();
              },
            ),
          ),
        );

        expect(windowData.width, 500);
        expect(windowData.height, 400);
        expect(windowData.size, const Size(500, 400));
        expect(windowData.aspect, ResponsiveWindowAspect.landscape);
        expect(windowData.category, ResponsiveWindowCategory.compact);
      },
    );

    testWidgets(
      'context.windowData uses the nearest ResponsiveWindow when scopes are nested',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1200, 900);

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        late ResponsiveWindowData outerWindowData;
        late ResponsiveWindowData innerWindowData;

        await tester.pumpWidget(
          constrainedResponsiveWindow(
            width: 1000,
            height: 700,
            child: Builder(
              builder: (outerContext) {
                outerWindowData = outerContext.windowData;

                return Center(
                  child: SizedBox(
                    width: 400,
                    height: 300,
                    child: ResponsiveWindow(
                      child: Builder(
                        builder: (innerContext) {
                          innerWindowData = innerContext.windowData;

                          return const SizedBox();
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );

        expect(outerWindowData.width, 1000);
        expect(outerWindowData.height, 700);
        expect(outerWindowData.category, ResponsiveWindowCategory.expanded);
        expect(outerWindowData.aspect, ResponsiveWindowAspect.landscape);

        expect(innerWindowData.width, 400);
        expect(innerWindowData.height, 300);
        expect(innerWindowData.category, ResponsiveWindowCategory.compact);
        expect(innerWindowData.aspect, ResponsiveWindowAspect.landscape);
      },
    );
  });

  group('ResponsiveWindow selective access', () {
    testWidgets(
      'returns null from all optional accessors without a scope',
      (tester) async {
        await tester.pumpWidget(
          Builder(
            builder: (context) {
              expect(ResponsiveWindow.maybeOf(context), isNull);
              expect(ResponsiveWindow.maybeCategoryOf(context), isNull);
              expect(ResponsiveWindow.maybeAspectOf(context), isNull);
              expect(context.maybeWindowData, isNull);
              expect(context.maybeWindowCategory, isNull);
              expect(context.maybeWindowAspect, isNull);
              return const SizedBox();
            },
          ),
        );
      },
    );

    testWidgets(
      'throws the same FlutterError from all required accessors',
      (tester) async {
        await tester.pumpWidget(
          Builder(
            builder: (context) {
              final List<String> messages = [];

              for (final callback in <Object? Function()>[
                () => ResponsiveWindow.of(context),
                () => ResponsiveWindow.categoryOf(context),
                () => ResponsiveWindow.aspectOf(context),
                () => context.windowData,
                () => context.windowCategory,
                () => context.windowAspect,
              ]) {
                try {
                  callback();
                  fail('Expected a FlutterError.');
                } on FlutterError catch (error) {
                  messages.add(error.toString());
                }
              }

              expect(messages, hasLength(6));
              expect(messages.toSet(), hasLength(1));
              expect(
                messages.first,
                contains('No ResponsiveWindow found in context.'),
              );

              return const SizedBox();
            },
          ),
        );
      },
    );

    testWidgets(
      'static and BuildContext accessors return equivalent values',
      (tester) async {
        await tester.pumpWidget(
          constrainedResponsiveWindow(
            width: 700,
            height: 500,
            child: Builder(
              builder: (context) {
                expect(ResponsiveWindow.of(context), context.windowData);
                expect(
                  ResponsiveWindow.maybeOf(context),
                  context.maybeWindowData,
                );
                expect(
                  ResponsiveWindow.categoryOf(context),
                  context.windowCategory,
                );
                expect(
                  ResponsiveWindow.maybeCategoryOf(context),
                  context.maybeWindowCategory,
                );
                expect(
                  ResponsiveWindow.aspectOf(context),
                  context.windowAspect,
                );
                expect(
                  ResponsiveWindow.maybeAspectOf(context),
                  context.maybeWindowAspect,
                );
                expect(context.windowCategory, ResponsiveWindowCategory.medium);
                expect(context.windowAspect, ResponsiveWindowAspect.landscape);
                return const SizedBox();
              },
            ),
          ),
        );
      },
    );

    testWidgets(
      'selective accessors use the nearest nested scope',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1800, 1400);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        late ResponsiveWindowCategory outerCategory;
        late ResponsiveWindowAspect outerAspect;
        late ResponsiveWindowCategory innerCategory;
        late ResponsiveWindowAspect innerAspect;

        await tester.pumpWidget(
          constrainedResponsiveWindow(
            width: 1100,
            height: 700,
            child: Builder(
              builder: (context) {
                outerCategory = context.windowCategory;
                outerAspect = context.windowAspect;
                return Center(
                  child: SizedBox(
                    width: 400,
                    height: 600,
                    child: ResponsiveWindow(
                      child: Builder(
                        builder: (context) {
                          innerCategory = context.windowCategory;
                          innerAspect = context.windowAspect;
                          return const SizedBox();
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );

        expect(outerCategory, ResponsiveWindowCategory.expanded);
        expect(outerAspect, ResponsiveWindowAspect.landscape);
        expect(innerCategory, ResponsiveWindowCategory.compact);
        expect(innerAspect, ResponsiveWindowAspect.portrait);
      },
    );

    testWidgets(
      'updates optional access when its scope is removed and restored',
      (tester) async {
        final scopeEnabled = ValueNotifier<bool>(true);
        addTearDown(scopeEnabled.dispose);

        final probeKey = GlobalKey<_DependencyProbeState>();
        final counter = _DependencyCounter();

        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1200, 900);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          testDirectionality(
            child: Center(
              child: SizedBox(
                width: 900,
                height: 600,
                child: ValueListenableBuilder<bool>(
                  valueListenable: scopeEnabled,
                  child: _DependencyProbe(
                    key: probeKey,
                    counter: counter,
                    read: (context) => context.maybeWindowCategory,
                  ),
                  builder: (context, enabled, child) =>
                      enabled ? ResponsiveWindow(child: child!) : child!,
                ),
              ),
            ),
          ),
        );

        expect(find.byKey(probeKey), findsOneWidget);
        expect(counter.value, ResponsiveWindowCategory.expanded);

        scopeEnabled.value = false;
        await tester.pump();

        expect(find.byKey(probeKey), findsOneWidget);
        expect(counter.value, isNull);

        scopeEnabled.value = true;
        await tester.pump();

        expect(find.byKey(probeKey), findsOneWidget);
        expect(counter.value, ResponsiveWindowCategory.expanded);
      },
    );
  });

  group('InheritedModel selective dependencies', () {
    testWidgets(
      'category observers ignore changes within the same category',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final categoryCounter = _DependencyCounter();
        final fullCounter = _DependencyCounter();
        final aspectCounter = _DependencyCounter();
        final resolvedCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 600,
          child: Stack(
            children: [
              _DependencyProbe(
                counter: categoryCounter,
                read: (context) => context.windowCategory,
              ),
              _DependencyProbe(
                counter: fullCounter,
                read: (context) => context.windowData,
              ),
              _DependencyProbe(
                counter: aspectCounter,
                read: (context) => context.windowAspect,
              ),
              _DependencyProbe(
                counter: resolvedCounter,
                read: (context) => const ResponsiveWindowValue<int>(
                  compact: 1,
                  expanded: 3,
                ).resolve(context),
              ),
            ],
          ),
        );

        expect(categoryCounter.changes, 1);
        expect(fullCounter.changes, 1);
        expect(aspectCounter.changes, 1);
        expect(resolvedCounter.changes, 1);

        harnessKey.currentState!.update(width: 950);
        await tester.pump();

        expect(categoryCounter.changes, 1);
        expect(aspectCounter.changes, 1);
        expect(resolvedCounter.changes, 1);
        expect(fullCounter.changes, 2);

        harnessKey.currentState!.update(width: 1000);
        await tester.pump();

        expect(categoryCounter.changes, 1);
        expect(aspectCounter.changes, 1);
        expect(resolvedCounter.changes, 1);
        expect(fullCounter.changes, 3);
        expect(categoryCounter.builds, 1);
        expect(aspectCounter.builds, 1);
        expect(resolvedCounter.builds, 1);
        expect(fullCounter.builds, 3);
      },
    );

    testWidgets(
      'crossing a breakpoint notifies category and resolve observers',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final categoryCounter = _DependencyCounter();
        final aspectCounter = _DependencyCounter();
        final resolvedCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 820,
          height: 600,
          child: Stack(
            children: [
              _DependencyProbe(
                counter: categoryCounter,
                read: (context) => ResponsiveWindow.categoryOf(context),
              ),
              _DependencyProbe(
                counter: aspectCounter,
                read: (context) => ResponsiveWindow.aspectOf(context),
              ),
              _DependencyProbe(
                counter: resolvedCounter,
                read: (context) => const ResponsiveWindowValue<int>(
                  compact: 1,
                  medium: 2,
                  expanded: 3,
                ).resolve(context),
              ),
            ],
          ),
        );

        harnessKey.currentState!.update(width: 840);
        await tester.pump();

        expect(categoryCounter.changes, 2);
        expect(aspectCounter.changes, 1);
        expect(resolvedCounter.changes, 2);
        expect(categoryCounter.value, ResponsiveWindowCategory.expanded);
        expect(resolvedCounter.value, 3);
      },
    );

    testWidgets(
      'height-only changes notify full data but not unchanged aspects',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final categoryCounter = _DependencyCounter();
        final aspectCounter = _DependencyCounter();
        final fullCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 500,
          child: Stack(
            children: [
              _DependencyProbe(
                counter: categoryCounter,
                read: (context) => context.windowCategory,
              ),
              _DependencyProbe(
                counter: aspectCounter,
                read: (context) => context.windowAspect,
              ),
              _DependencyProbe(
                counter: fullCounter,
                read: (context) => context.windowData,
              ),
            ],
          ),
        );

        harnessKey.currentState!.update(height: 700);
        await tester.pump();

        expect(categoryCounter.changes, 1);
        expect(aspectCounter.changes, 1);
        expect(fullCounter.changes, 2);
        expect(categoryCounter.builds, 1);
        expect(aspectCounter.builds, 1);
        expect(fullCounter.builds, 2);
        expect((fullCounter.value! as ResponsiveWindowData).height, 700);
      },
    );

    testWidgets(
      'aspect changes notify aspect but not unchanged category',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final categoryCounter = _DependencyCounter();
        final aspectCounter = _DependencyCounter();
        final fullCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 600,
          child: Stack(
            children: [
              _DependencyProbe(
                counter: categoryCounter,
                read: (context) => context.windowCategory,
              ),
              _DependencyProbe(
                counter: aspectCounter,
                read: (context) => context.windowAspect,
              ),
              _DependencyProbe(
                counter: fullCounter,
                read: (context) => context.windowData,
              ),
            ],
          ),
        );

        harnessKey.currentState!.update(height: 900);
        await tester.pump();
        expect(categoryCounter.changes, 1);
        expect(aspectCounter.changes, 2);
        expect(fullCounter.changes, 2);
        expect(aspectCounter.value, ResponsiveWindowAspect.square);

        harnessKey.currentState!.update(height: 1000);
        await tester.pump();
        expect(categoryCounter.changes, 1);
        expect(aspectCounter.changes, 3);
        expect(fullCounter.changes, 3);
        expect(aspectCounter.value, ResponsiveWindowAspect.portrait);
      },
    );

    testWidgets(
      'combined category and aspect dependencies notify for either change',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final combinedCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 600,
          child: _DependencyProbe(
            counter: combinedCounter,
            read: (context) => (
              context.windowCategory,
              context.windowAspect,
            ),
          ),
        );

        harnessKey.currentState!.update(width: 920);
        await tester.pump();
        expect(combinedCounter.changes, 1);

        harnessKey.currentState!.update(height: 920);
        await tester.pump();
        expect(combinedCounter.changes, 2);

        harnessKey.currentState!.update(width: 1200);
        await tester.pump();
        expect(combinedCounter.changes, 3);
      },
    );

    testWidgets(
      'complete data dependency overrides selective filtering',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final mixedCounter = _DependencyCounter();
        final fullCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 600,
          child: Stack(
            children: [
              _DependencyProbe(
                counter: mixedCounter,
                read: (context) => (
                  context.windowCategory,
                  context.windowData,
                ),
              ),
              _DependencyProbe(
                counter: fullCounter,
                read: (context) => context.windowData,
              ),
            ],
          ),
        );

        harnessKey.currentState!.update(width: 920);
        await tester.pump();
        expect(mixedCounter.changes, 2);
        expect(fullCounter.changes, 2);
      },
    );

    testWidgets(
      'category observers ignore breakpoint changes that preserve the category',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final categoryCounter = _DependencyCounter();
        final aspectCounter = _DependencyCounter();
        final fullCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 600,
          child: Stack(
            children: [
              _DependencyProbe(
                counter: categoryCounter,
                read: (context) => context.windowCategory,
              ),
              _DependencyProbe(
                counter: aspectCounter,
                read: (context) => context.windowAspect,
              ),
              _DependencyProbe(
                counter: fullCounter,
                read: (context) => context.windowData,
              ),
            ],
          ),
        );

        harnessKey.currentState!.update(
          breakpoints: const ResponsiveWindowBreakpoints(
            compact: 620,
            medium: 850,
            expanded: 1250,
            large: 1650,
          ),
        );
        await tester.pump();
        expect(categoryCounter.changes, 1);
        expect(aspectCounter.changes, 1);
        expect(fullCounter.changes, 2);

        harnessKey.currentState!.update(
          breakpoints: const ResponsiveWindowBreakpoints(
            compact: 620,
            medium: 950,
            expanded: 1250,
            large: 1650,
          ),
        );
        await tester.pump();
        expect(categoryCounter.changes, 2);
        expect(aspectCounter.changes, 1);
        expect(fullCounter.changes, 3);
        expect(categoryCounter.value, ResponsiveWindowCategory.medium);
      },
    );

    testWidgets(
      'equal breakpoints do not notify complete data observers',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final fullCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 600,
          child: _DependencyProbe(
            counter: fullCounter,
            read: (context) => context.windowData,
          ),
        );

        final ResponsiveWindowBreakpoints equivalentBreakpoints =
            // ignore: prefer_const_constructors
            ResponsiveWindowBreakpoints(
          compact: 600,
          medium: 840,
          expanded: 1200,
          large: 1600,
        );

        expect(
          identical(
            equivalentBreakpoints,
            ResponsiveWindowBreakpoints.material3,
          ),
          isFalse,
        );

        expect(
          equivalentBreakpoints,
          ResponsiveWindowBreakpoints.material3,
        );

        harnessKey.currentState!.update(
          breakpoints: equivalentBreakpoints,
        );

        await tester.pump();
        expect(fullCounter.changes, 1);
        expect(fullCounter.builds, 1);
      },
    );

    testWidgets(
      'unchanged window data does not notify complete observers',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final fullCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 600,
          child: _DependencyProbe(
            counter: fullCounter,
            read: (context) => context.windowData,
          ),
        );

        harnessKey.currentState!.update(width: 900, height: 600);
        await tester.pump();

        expect(fullCounter.changes, 1);
        expect(fullCounter.builds, 1);
      },
    );

    testWidgets(
      'category dependency tracks category even if fallback value is equal',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final resolvedCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 600,
          child: _DependencyProbe(
            counter: resolvedCounter,
            read: (context) => const ResponsiveWindowValue<int>(
              compact: 1,
              expanded: 3,
            ).resolve(context),
          ),
        );

        expect(resolvedCounter.value, 3);
        harnessKey.currentState!.update(width: 1200);
        await tester.pump();

        expect(resolvedCounter.changes, 2);
        expect(resolvedCounter.builds, 2);
        expect(resolvedCounter.value, 3);
      },
    );

    testWidgets(
      'a nested scope isolates selective dependencies from outer changes',
      (tester) async {
        final outerKey = GlobalKey<_WindowHarnessState>();
        final innerKey = GlobalKey<_WindowHarnessState>();
        final innerCounter = _DependencyCounter();
        final outerCounter = _DependencyCounter();

        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(2400, 1800);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _WindowHarness(
            key: outerKey,
            width: 1300,
            height: 1100,
            child: Stack(
              children: [
                _DependencyProbe(
                  counter: outerCounter,
                  read: (context) => context.windowCategory,
                ),
                _WindowHarness(
                  key: innerKey,
                  width: 500,
                  height: 700,
                  child: _DependencyProbe(
                    counter: innerCounter,
                    read: (context) => context.windowCategory,
                  ),
                ),
              ],
            ),
          ),
        );

        expect(outerCounter.value, ResponsiveWindowCategory.large);
        expect(innerCounter.value, ResponsiveWindowCategory.compact);

        outerKey.currentState!.update(width: 1100);
        await tester.pump();

        expect(outerCounter.changes, 2);
        expect(outerCounter.value, ResponsiveWindowCategory.expanded);
        expect(innerCounter.changes, 1);
        expect(innerCounter.value, ResponsiveWindowCategory.compact);

        innerKey.currentState!.update(width: 650);
        await tester.pump();

        expect(innerCounter.changes, 2);
        expect(innerCounter.value, ResponsiveWindowCategory.medium);
        expect(outerCounter.changes, 2);
      },
    );

    testWidgets(
      'ResponsiveWindowBuilder reads updated width within the same category',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        final builderCounter = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 600,
          child: ResponsiveWindowBuilder(
            compact: (context, data) => const SizedBox(),
            expanded: (context, data) {
              builderCounter.builds++;
              builderCounter.value = data.width;
              return Text(data.width.toStringAsFixed(1));
            },
          ),
        );

        expect(builderCounter.value, 900);
        harnessKey.currentState!.update(width: 950);
        await tester.pump();
        expect(builderCounter.builds, greaterThan(1));
        expect(builderCounter.value, 950);
        expect(find.text('950.0'), findsOneWidget);
      },
    );
  });

  group('ResponsiveWindowValue', () {
    testWidgets(
      'compares category selection with full-data builds',
      (tester) async {
        int fullBuilds = 0;
        int listBuilds = 0;
        int gridBuilds = 0;

        Widget fullLayout(BuildContext context, ResponsiveWindowData data) {
          fullBuilds++;
          return Text('Width ${data.width}');
        }

        final layouts = ResponsiveWindowValue<WidgetBuilder>(
          compact: (context) {
            listBuilds++;
            return const Text('List');
          },
          expanded: (context) {
            gridBuilds++;
            return const Text('Grid');
          },
        );

        // Reuse the subtree so the parent does not force either builder to run.
        final child = Column(
          children: [
            ResponsiveWindowBuilder(compact: fullLayout, expanded: fullLayout),
            Builder(
              builder: (context) {
                final buildLayout = layouts.resolve(context);
                return buildLayout(context);
              },
            ),
          ],
        );

        Future<void> resize(double width, {double height = 300}) {
          return tester.pumpWidget(
            constrainedResponsiveWindow(
              width: width,
              height: height,
              breakpoints: const ResponsiveWindowBreakpoints(
                compact: 300,
                medium: 500,
                expanded: 600,
                large: 700,
              ),
              child: child,
            ),
          );
        }

        await resize(250);
        expect([fullBuilds, listBuilds, gridBuilds], [1, 1, 0]);
        await resize(275);
        await resize(275, height: 350);
        expect([fullBuilds, listBuilds, gridBuilds], [3, 1, 0]);

        // Medium still uses compact, but the category changed.
        await resize(300);
        expect([fullBuilds, listBuilds, gridBuilds], [4, 2, 0]);
        expect(find.text('List'), findsOneWidget);
        await resize(500);
        await resize(550);
        expect([fullBuilds, listBuilds, gridBuilds], [6, 2, 1]);
        expect(find.text('Grid'), findsOneWidget);
        expect(find.text('Width ${550.0}'), findsOneWidget);
      },
    );

    test(
      'resolves exact configured values for each category',
      () {
        const ResponsiveWindowValue<String> value =
            ResponsiveWindowValue<String>(
          compact: 'compact',
          medium: 'medium',
          expanded: 'expanded',
          large: 'large',
          extraLarge: 'extraLarge',
        );

        expect(value.resolveFor(ResponsiveWindowCategory.compact), 'compact');
        expect(value.resolveFor(ResponsiveWindowCategory.medium), 'medium');
        expect(
          value.resolveFor(ResponsiveWindowCategory.expanded),
          'expanded',
        );
        expect(value.resolveFor(ResponsiveWindowCategory.large), 'large');
        expect(
          value.resolveFor(ResponsiveWindowCategory.extraLarge),
          'extraLarge',
        );
      },
    );

    test(
      'falls back to the nearest smaller configured value',
      () {
        const ResponsiveWindowValue<String> value =
            ResponsiveWindowValue<String>(
          compact: 'compact',
          medium: 'medium',
          large: 'large',
        );

        expect(value.resolveFor(ResponsiveWindowCategory.compact), 'compact');
        expect(value.resolveFor(ResponsiveWindowCategory.medium), 'medium');
        expect(value.resolveFor(ResponsiveWindowCategory.expanded), 'medium');
        expect(value.resolveFor(ResponsiveWindowCategory.large), 'large');
        expect(value.resolveFor(ResponsiveWindowCategory.extraLarge), 'large');
      },
    );

    test(
      'uses compact as the base fallback',
      () {
        const ResponsiveWindowValue<int> value = ResponsiveWindowValue<int>(
          compact: 1,
        );

        expect(value.resolveFor(ResponsiveWindowCategory.compact), 1);
        expect(value.resolveFor(ResponsiveWindowCategory.medium), 1);
        expect(value.resolveFor(ResponsiveWindowCategory.expanded), 1);
        expect(value.resolveFor(ResponsiveWindowCategory.large), 1);
        expect(value.resolveFor(ResponsiveWindowCategory.extraLarge), 1);
      },
    );

    test(
      'treats optional null values as not configured',
      () {
        const ResponsiveWindowValue<String> value =
            ResponsiveWindowValue<String>(
          compact: 'compact',
          medium: null,
          expanded: 'expanded',
          large: null,
        );

        expect(value.resolveFor(ResponsiveWindowCategory.medium), 'compact');
        expect(value.resolveFor(ResponsiveWindowCategory.large), 'expanded');
        expect(
          value.resolveFor(ResponsiveWindowCategory.extraLarge),
          'expanded',
        );
      },
    );

    test(
      'resolveWith uses the category from the supplied custom breakpoints',
      () {
        const columns = ResponsiveWindowValue<int>(
          compact: 1,
          medium: 2,
          expanded: 3,
        );
        const limits = ResponsiveWindowBreakpoints(
          compact: 640,
          medium: 900,
          expanded: 1280,
          large: 1680,
        );

        expect(columns.resolveWith(dataForWidth(840)), 3);
        expect(columns.resolveWith(dataForWidth(840, breakpoints: limits)), 2);
        expect(columns.resolveWith(dataForWidth(900, breakpoints: limits)), 3);
        expect(columns.resolveWith(dataForWidth(2000, breakpoints: limits)), 3);
      },
    );

    test(
      'a nullable compact value remains the fallback until the first override',
      () {
        const label = ResponsiveWindowValue<String?>(
          compact: null,
          expanded: 'Details',
        );
        const empty = ResponsiveWindowValue<String?>(compact: null);

        for (final category in ResponsiveWindowCategory.values) {
          expect(empty.resolveFor(category), isNull);
        }
        expect(label.resolveWith(dataForWidth(0)), isNull);
        expect(label.resolveFor(ResponsiveWindowCategory.medium), isNull);
        expect(label.resolveWith(dataForWidth(840)), 'Details');
        expect(
          label.resolveFor(ResponsiveWindowCategory.extraLarge),
          'Details',
        );
      },
    );

    test(
      'false, zero and an empty string are explicit overrides',
      () {
        const enabled = ResponsiveWindowValue<bool>(
          compact: true,
          medium: false,
        );
        const inset = ResponsiveWindowValue<int>(compact: 8, medium: 0);
        const label = ResponsiveWindowValue<String>(compact: 'Pay', medium: '');
        final data = dataForWidth(900);

        expect(enabled.resolveWith(data), isFalse);
        expect(inset.resolveWith(data), 0);
        expect(label.resolveWith(data), isEmpty);
      },
    );

    test(
      'all 16 optional configurations fall back only to smaller categories',
      () {
        const widths = <double>[320, 600, 840, 1200, 1600];
        for (int mask = 0; mask < 16; mask++) {
          final value = _valuesForMask(mask);
          final points = _pointsForMask(mask);

          for (int i = 0; i < widths.length; i++) {
            final width = widths[i];
            final data = dataForWidth(width);
            final category = ResponsiveWindowCategory.values[i];
            final expected = points.lastWhere((p) => p.width <= width).value;
            final reason = 'mask=$mask, category=$category';
            expect(value.resolveFor(category), expected, reason: reason);
            expect(value.resolveWith(data), expected, reason: reason);
          }
        }
      },
    );

    testWidgets(
      'resolve uses the responsive category from context',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1000, 700);

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        late int resolvedValue;

        await tester.pumpWidget(
          constrainedResponsiveWindow(
            width: 900,
            height: 500,
            child: Builder(
              builder: (context) {
                resolvedValue = const ResponsiveWindowValue<int>(
                  compact: 1,
                  medium: 2,
                  expanded: 3,
                ).resolve(context);

                return const SizedBox();
              },
            ),
          ),
        );

        expect(resolvedValue, 3);
      },
    );

    test(
      'resolveFor supports all explicit categories without a widget tree',
      () {
        const value = ResponsiveWindowValue<int>(
          compact: 10,
          expanded: 30,
          extraLarge: 50,
        );

        expect(value.resolveFor(ResponsiveWindowCategory.compact), 10);
        expect(value.resolveFor(ResponsiveWindowCategory.medium), 10);
        expect(value.resolveFor(ResponsiveWindowCategory.expanded), 30);
        expect(value.resolveFor(ResponsiveWindowCategory.large), 30);
        expect(value.resolveFor(ResponsiveWindowCategory.extraLarge), 50);
      },
    );

    testWidgets(
      'resolve throws FlutterError without ResponsiveWindow',
      (tester) async {
        await tester.pumpWidget(
          Builder(
            builder: (context) {
              expect(
                () => const ResponsiveWindowValue<int>(compact: 1)
                    .resolve(context),
                throwsA(isA<FlutterError>()),
              );

              return const SizedBox();
            },
          ),
        );
      },
    );
  });

  group('ResponsiveWindowNumericValue.interpolateWith', () {
    const spacing = ResponsiveWindowValue<double>(
      compact: 12,
      medium: 16,
      expanded: 24,
    );

    test(
      'returns exact reference values and interpolates common app widths',
      () {
        expect(spacing.interpolateWith(dataForWidth(0)), 12.0);
        expect(spacing.interpolateWith(dataForWidth(600)), 16.0);
        expect(spacing.interpolateWith(dataForWidth(840)), 24.0);

        final expected = <double, double>{
          360: 14.4,
          400: 44 / 3,
          700: 58 / 3,
          720: 20,
          780: 22,
          1089: 24,
          1920: 24,
        };
        for (final entry in expected.entries) {
          final width = entry.key;
          expect(
            spacing.interpolateWith(dataForWidth(width)),
            closeTo(entry.value, 1e-10),
            reason: 'width=$width',
          );
        }
      },
    );

    test(
      'a large reference extends the interpolation beyond expanded',
      () {
        const extended = ResponsiveWindowValue<double>(
          compact: 12,
          medium: 16,
          expanded: 24,
          large: 32,
        );
        final data = dataForWidth(1089);
        expect(spacing.interpolateWith(data), 24.0);
        expect(extended.interpolateWith(data), closeTo(443 / 15, 1e-10));
        expect(extended.interpolateWith(dataForWidth(1200)), 32.0);
        expect(extended.interpolateWith(dataForWidth(1600)), 32.0);
      },
    );

    test(
      'a compact-only value stays constant for every width',
      () {
        const value = ResponsiveWindowValue<double>(compact: 12.75);
        for (final width in const <double>[0, 360, 600, 900, 1600, 4096]) {
          expect(value.interpolateWith(dataForWidth(width)), 12.75);
        }
      },
    );

    test(
      'omitted categories are skipped while equal references form a plateau',
      () {
        const direct = ResponsiveWindowValue<double>(
          compact: 12,
          expanded: 24,
        );
        const plateau = ResponsiveWindowValue<double>(
          compact: 12,
          medium: 12,
          expanded: 24,
        );

        expect(direct.resolveWith(dataForWidth(420)), 12.0);
        expect(direct.interpolateWith(dataForWidth(420)), 18.0);
        expect(
          direct.interpolateWith(dataForWidth(600)),
          closeTo(144 / 7, 1e-10),
        );
        expect(plateau.interpolateWith(dataForWidth(420)), 12.0);
        expect(plateau.interpolateWith(dataForWidth(600)), 12.0);
        expect(plateau.interpolateWith(dataForWidth(720)), 18.0);
        expect(plateau.interpolateWith(dataForWidth(1089)), 24.0);
      },
    );

    test(
      'interpolates directly from compact to extraLarge',
      () {
        const value = ResponsiveWindowValue<int>(compact: 0, extraLarge: 80);
        for (final width in const <double>[300, 600, 840, 1200, 1600]) {
          expect(
            value.interpolateWith(dataForWidth(width)),
            closeTo(width / 20, 1e-10),
            reason: 'width=$width',
          );
        }
        expect(value.interpolateWith(dataForWidth(2400)), 80.0);
      },
    );

    test(
      'fractional breakpoints and values use the local lower boundaries',
      () {
        const limits = ResponsiveWindowBreakpoints(
          compact: 500.25,
          medium: 800.75,
          expanded: 1200.25,
          large: 1700.75,
        );
        const value = ResponsiveWindowValue<double>(
          compact: 2.5,
          medium: 6.5,
          expanded: 8.25,
          large: 4.25,
          extraLarge: -3.75,
        );
        final expected = <double, double>{
          250.125: 4.5,
          500.25: 6.5,
          650.5: 7.375,
          800.75: 8.25,
          1000.5: 6.25,
          1200.25: 4.25,
          1450.5: 0.25,
          1700.75: -3.75,
          2048: -3.75,
        };

        for (final entry in expected.entries) {
          final width = entry.key;
          final data = dataForWidth(width, breakpoints: limits);
          expect(
            value.interpolateWith(data),
            closeTo(entry.value, 1e-10),
            reason: 'width=$width',
          );
        }
      },
    );

    test(
      'all 16 configurations pass through their anchors and stay linear',
      () {
        for (int mask = 0; mask < 16; mask++) {
          final value = _valuesForMask(mask);
          final points = _pointsForMask(mask);

          for (final point in points) {
            expect(
              value.interpolateWith(dataForWidth(point.width)),
              point.value,
              reason: 'mask=$mask, anchor=$point',
            );
          }

          for (int i = 1; i < points.length; i++) {
            final left = points[i - 1];
            final right = points[i];
            for (final fraction in const [0.001, 0.25, 0.5, 0.75, 0.999]) {
              final width = left.width + (right.width - left.width) * fraction;
              final expected =
                  left.value + (right.value - left.value) * fraction;
              expect(
                value.interpolateWith(dataForWidth(width)),
                closeTo(expected, 1e-9),
                reason: 'mask=$mask, width=$width, fraction=$fraction',
              );
            }
          }

          expect(
            value.interpolateWith(dataForWidth(points.last.width + 1000)),
            points.last.value,
            reason: 'mask=$mask, beyond last configured point',
          );
        }
      },
    );

    test(
      'approaches each configured boundary continuously from both sides',
      () {
        final value = _valuesForMask(15);
        for (final point in _pointsForMask(15).skip(1)) {
          for (final delta in const [-0.000001, 0.000001]) {
            final width = point.width + delta;
            expect(
              value.interpolateWith(dataForWidth(width)),
              closeTo(point.value, 1e-6),
              reason: 'width=$width',
            );
          }
        }
      },
    );

    test(
      'int, double and mixed num inputs yield fractional double results',
      () {
        const integers = ResponsiveWindowValue<int>(compact: 1, medium: 4);
        const doubles = ResponsiveWindowValue<double>(compact: 1, medium: 4);
        const mixed = ResponsiveWindowValue<num>(compact: 1, medium: 4.0);
        final data = dataForWidth(300);

        double read<T extends num>(ResponsiveWindowValue<T> value) {
          return value.interpolateWith(data);
        }

        final double fromInts = integers.interpolateWith(data);
        final double fromDoubles = doubles.interpolateWith(data);
        final double fromMixed = mixed.interpolateWith(data);

        expect(fromInts, 2.5);
        expect(fromDoubles, 2.5);
        expect(fromMixed, 2.5);
        expect(read(integers), 2.5);
        expect(read(doubles), 2.5);
        expect(read(mixed), 2.5);
        expect(integers.resolveWith(data), 1);
      },
    );

    test(
      'extreme opposite finite endpoints have a finite midpoint',
      () {
        const value = ResponsiveWindowValue<double>(
          compact: -double.maxFinite,
          medium: double.maxFinite,
        );
        expect(value.interpolateWith(dataForWidth(0)), -double.maxFinite);
        expect(value.interpolateWith(dataForWidth(300)), 0);
        expect(value.interpolateWith(dataForWidth(600)), double.maxFinite);
      },
    );

    test(
      'finite widths below zero clamp to the first reference',
      () {
        expect(spacing.interpolateWith(dataForWidth(-1)), 12.0);
      },
    );

    test(
      'rejects non-finite widths even for a constant configuration',
      () {
        const value = ResponsiveWindowValue<int>(compact: 1);
        for (final width in const [
          double.nan,
          double.infinity,
          double.negativeInfinity,
        ]) {
          expect(
            () => value.interpolateWith(dataForWidth(width)),
            throwsArgumentError,
            reason: 'width=$width',
          );
        }
      },
    );

    test(
      'rejects each non-finite value even outside the current interval',
      () {
        for (final invalid in const [
          double.nan,
          double.infinity,
          double.negativeInfinity,
        ]) {
          final cases = [
            ResponsiveWindowValue<double>(compact: invalid),
            ResponsiveWindowValue<double>(compact: 1, medium: invalid),
            ResponsiveWindowValue<double>(compact: 1, expanded: invalid),
            ResponsiveWindowValue<double>(compact: 1, large: invalid),
            ResponsiveWindowValue<double>(compact: 1, extraLarge: invalid),
          ];

          for (int i = 0; i < cases.length; i++) {
            final value = cases[i];
            final category = ResponsiveWindowCategory.values[i];
            expect(
              () => value.interpolateWith(dataForWidth(0)),
              throwsArgumentError,
              reason: 'category=$category, value=$invalid',
            );
          }
        }
      },
    );
  });

  group('Responsive window usage during resizing', () {
    const padding = ResponsiveWindowValue<int>(
      compact: 12,
      medium: 16,
      expanded: 24,
    );

    testWidgets(
      'fluid padding resizes the content without rebuilding a stable grid',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        const gridKey = ValueKey<String>('grid');
        const columns = ResponsiveWindowValue<int>(
          compact: 1,
          medium: 2,
          expanded: 3,
        );
        int gridBuilds = 0;
        int columnCount = 0;

        // The same widget instance isolates the grid's inherited dependency.
        final grid = Builder(
          builder: (context) {
            gridBuilds++;
            columnCount = columns.resolve(context);
            return const SizedBox.expand(key: gridKey);
          },
        );

        await _pumpHarness(
          tester,
          key: key,
          width: 660,
          height: 500,
          child: Builder(
            builder: (context) {
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: padding.interpolate(context),
                ),
                child: grid,
              );
            },
          ),
        );

        double gridWidth() => tester.getSize(find.byKey(gridKey)).width;

        expect(gridWidth(), 624); // 660 - 2 * 18
        expect(columnCount, 2);
        expect(gridBuilds, 1);

        key.currentState!.update(width: 780);
        await tester.pump();
        expect(gridWidth(), 736); // 780 - 2 * 22
        expect(columnCount, 2);
        expect(gridBuilds, 1);

        key.currentState!.update(width: 840);
        await tester.pump();
        expect(gridWidth(), 792); // 840 - 2 * 24
        expect(columnCount, 3);
        expect(gridBuilds, 2);

        key.currentState!.update(width: 660);
        await tester.pump();
        expect(gridWidth(), 624);
        expect(columnCount, 2);
        expect(gridBuilds, 3);
      },
    );

    testWidgets(
      'changing breakpoints can change padding without changing category',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final fluid = _DependencyCounter();
        final discrete = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: key,
          width: 700,
          height: 500,
          child: Stack(
            children: [
              _DependencyProbe(counter: fluid, read: padding.interpolate),
              _DependencyProbe(counter: discrete, read: padding.resolve),
            ],
          ),
        );

        expect(fluid.value, closeTo(58 / 3, 1e-10));
        expect(discrete.value, 16);

        key.currentState!.update(
          breakpoints: const ResponsiveWindowBreakpoints(
            compact: 640,
            medium: 900,
            expanded: 1280,
            large: 1680,
          ),
        );
        await tester.pump();

        expect(fluid.value, closeTo(232 / 13, 1e-10));
        expect(fluid.changes, 2);
        expect(fluid.builds, 2);
        expect(discrete.value, 16);
        expect(discrete.changes, 1);
        expect(discrete.builds, 1);

        key.currentState!.update(
          breakpoints: ResponsiveWindowBreakpoints.material3,
        );
        await tester.pump();
        expect(fluid.value, closeTo(58 / 3, 1e-10));
        expect(discrete.builds, 1);
      },
    );

    testWidgets(
      'interpolation ignores height changes and tracks width within a category',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final fluid = _DependencyCounter();
        await _pumpHarness(
          tester,
          key: key,
          width: 720,
          height: 500,
          child: _DependencyProbe(counter: fluid, read: padding.interpolate),
        );

        expect(fluid.value, 20.0);
        key.currentState!.update(height: 1000);
        await tester.pump();
        expect(fluid.changes, 1);
        expect(fluid.builds, 1);
        expect(fluid.value, 20.0);

        key.currentState!.update(width: 780);
        await tester.pump();
        expect(fluid.changes, 2);
        expect(fluid.builds, 2);
        expect(fluid.value, 22.0);
      },
    );

    testWidgets(
      'interpolation combines with aspect and complete data dependencies',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final combined = _DependencyCounter();
        final complete = _DependencyCounter();

        await _pumpHarness(
          tester,
          key: key,
          width: 720,
          height: 500,
          child: Stack(
            children: [
              _DependencyProbe(
                counter: combined,
                read: (context) => (
                  padding.interpolate(context),
                  context.windowAspect,
                ),
              ),
              _DependencyProbe(
                counter: complete,
                read: (context) => (
                  context.windowData.height,
                  padding.interpolate(context),
                ),
              ),
            ],
          ),
        );

        key.currentState!.update(height: 600);
        await tester.pump();
        expect(combined.builds, 1);
        expect(complete.value, (600.0, 20.0));
        expect(complete.builds, 2);

        key.currentState!.update(height: 900);
        await tester.pump();
        expect(combined.value, (20.0, ResponsiveWindowAspect.portrait));
        expect(combined.builds, 2);

        key.currentState!.update(width: 780);
        await tester.pump();
        expect(combined.value, (22.0, ResponsiveWindowAspect.portrait));
        expect(combined.builds, 3);
        expect(complete.value, (900.0, 22.0));
      },
    );

    testWidgets(
      'a zero-sized scope is bounded and can grow from the compact value',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final fluid = _DependencyCounter();
        await _pumpHarness(
          tester,
          key: key,
          width: 0,
          height: 0,
          child: _DependencyProbe(counter: fluid, read: padding.interpolate),
        );
        expect(fluid.value, 12.0);
        key.currentState!.update(width: 300, height: 400);
        await tester.pump();
        expect(fluid.value, 14.0);
      },
    );

    testWidgets(
      'equal-sized scopes interpolate independently with their own breakpoints',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final outer = _DependencyCounter();
        final inner = _DependencyCounter();
        await _pumpHarness(
          tester,
          key: key,
          width: 700,
          height: 500,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _DependencyProbe(counter: outer, read: padding.interpolate),
              ResponsiveWindow(
                child: _DependencyProbe(
                  counter: inner,
                  read: padding.interpolate,
                ),
              ),
            ],
          ),
        );
        expect(outer.value, closeTo(58 / 3, 1e-10));
        expect(inner.value, outer.value);

        key.currentState!.update(
          breakpoints: const ResponsiveWindowBreakpoints(
            compact: 640,
            medium: 900,
            expanded: 1280,
            large: 1680,
          ),
        );
        await tester.pump();
        expect(outer.value, closeTo(232 / 13, 1e-10));
        expect(inner.value, closeTo(58 / 3, 1e-10));
        expect(inner.builds, 1);
      },
    );

    testWidgets(
      'a nested panel uses its own breakpoints and ignores outer resizes',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final outer = _DependencyCounter();
        final inner = _DependencyCounter();
        const limits = ResponsiveWindowBreakpoints(
          compact: 400,
          medium: 800,
          expanded: 1000,
          large: 1400,
        );

        await _pumpHarness(
          tester,
          key: key,
          width: 1200,
          height: 700,
          child: Stack(
            children: [
              _DependencyProbe(counter: outer, read: padding.interpolate),
              SizedBox(
                width: 600,
                height: 400,
                child: ResponsiveWindow(
                  breakpoints: limits,
                  child: _DependencyProbe(
                    counter: inner,
                    read: padding.interpolate,
                  ),
                ),
              ),
            ],
          ),
        );

        expect(outer.value, 24.0);
        expect(inner.value, 20.0);
        key.currentState!.update(width: 720);
        await tester.pump();
        expect(outer.value, 20.0);
        expect(inner.builds, 1);

        // The outer width now constrains the previously fixed panel.
        key.currentState!.update(width: 500);
        await tester.pump();
        expect(inner.value, 18.0);
        expect(inner.builds, 2);
        expect(outer.value, closeTo(46 / 3, 1e-10));
      },
    );

    testWidgets(
      'context and explicit APIs agree when growing and shrinking',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final probe = _DependencyCounter();
        await _pumpHarness(
          tester,
          key: key,
          width: 360,
          height: 600,
          child: _DependencyProbe(
            counter: probe,
            read: (context) {
              final data = context.windowData;
              final category = context.windowCategory;
              expect(padding.resolve(context), padding.resolveWith(data));
              expect(padding.resolve(context), padding.resolveFor(category));
              expect(
                padding.interpolate(context),
                padding.interpolateWith(data),
              );
              return data.width;
            },
          ),
        );

        expect(probe.value, 360);
        for (final width in const <double>[
          600,
          840,
          1200,
          1600,
          1800,
          1450,
          1000,
          720,
          599.5,
          0,
          360
        ]) {
          key.currentState!.update(width: width);
          await tester.pump();
          expect(probe.value, width);
        }
      },
    );

    testWidgets(
      'widget values switch navigation at the configured breakpoint only',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        const navigation = ResponsiveWindowValue<Widget>(
          compact: Text('Bottom navigation'),
          expanded: Text('Navigation rail'),
        );

        await _pumpHarness(
          tester,
          key: key,
          width: 599,
          height: 400,
          child: Builder(builder: navigation.resolve),
        );

        expect(find.text('Bottom navigation'), findsOneWidget);
        for (final width in const <double>[600, 839.75, 840, 1700, 720]) {
          key.currentState!.update(width: width);
          await tester.pump();
          final rail = width >= 840;
          expect(
            find.text('Navigation rail'),
            rail ? findsOneWidget : findsNothing,
            reason: 'width=$width',
          );
          expect(
            find.text('Bottom navigation'),
            rail ? findsNothing : findsOneWidget,
            reason: 'width=$width',
          );
        }
      },
    );

    testWidgets(
      'a fallback builder receives the actual category and fluid spacing',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        const columns = ResponsiveWindowValue<int>(compact: 1, medium: 2);
        await _pumpHarness(
          tester,
          key: key,
          width: 660,
          height: 500,
          child: ResponsiveWindowBuilder(
            compact: (context, data) {
              final count = columns.resolveWith(data);
              final inset = padding.interpolateWith(data).toStringAsFixed(1);
              return Text('$count columns, $inset padding');
            },
            expanded: (context, data) => const Text('Wide grid'),
          ),
        );

        expect(find.text('2 columns, 18.0 padding'), findsOneWidget);
        key.currentState!.update(width: 780);
        await tester.pump();
        expect(find.text('2 columns, 22.0 padding'), findsOneWidget);
        key.currentState!.update(width: 840);
        await tester.pump();
        expect(find.text('Wide grid'), findsOneWidget);
      },
    );

    testWidgets(
      'a range-based toolbar observes category changes, not every pixel',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final toolbar = _DependencyCounter();
        await _pumpHarness(
          tester,
          key: key,
          width: 599.5,
          height: 500,
          child: _DependencyProbe(
            counter: toolbar,
            read: (context) => context.windowCategory.isBetween(
              ResponsiveWindowCategory.medium,
              ResponsiveWindowCategory.large,
            ),
          ),
        );

        expect(toolbar.value, isFalse);
        key.currentState!.update(width: 600);
        await tester.pump();
        expect(toolbar.value, isTrue);
        expect(toolbar.builds, 2);

        key.currentState!.update(width: 839.5, height: 900);
        await tester.pump();
        expect(toolbar.builds, 2);

        // The boolean stays true, but the observed category changes.
        key.currentState!.update(width: 1200);
        await tester.pump();
        expect(toolbar.value, isTrue);
        expect(toolbar.builds, 3);

        key.currentState!.update(width: 1600);
        await tester.pump();
        expect(toolbar.value, isFalse);
        expect(toolbar.builds, 4);
      },
    );

    testWidgets(
      'a complete dependency is retained after a later selective read',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final counter = _DependencyCounter();
        bool readAll = true;

        await _pumpHarness(
          tester,
          key: key,
          width: 900,
          height: 500,
          child: _DependencyProbe(
            counter: counter,
            read: (context) =>
                readAll ? context.windowData : context.windowCategory,
          ),
        );
        expect(counter.value, isA<ResponsiveWindowData>());

        readAll = false;
        key.currentState!.update(width: 920);
        await tester.pump();
        expect(counter.value, ResponsiveWindowCategory.expanded);

        key.currentState!.update(width: 940);
        await tester.pump();
        expect(counter.changes, 3);
        expect(counter.builds, 3);
      },
    );

    testWidgets(
      'root scope classifies logical pixels on a high-density display',
      (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(1199, 1600);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final counter = _DependencyCounter();
        await tester.pumpWidget(
          ResponsiveWindow(
            child: _DependencyProbe(
              counter: counter,
              read: (context) => context.windowData,
            ),
          ),
        );

        final first = counter.value! as ResponsiveWindowData;
        expect(first.size, const Size(599.5, 800));
        expect(first.category, ResponsiveWindowCategory.compact);

        tester.view.physicalSize = const Size(1200, 1600);
        await tester.pump();
        final second = counter.value! as ResponsiveWindowData;
        expect(second.size, const Size(600, 800));
        expect(second.category, ResponsiveWindowCategory.medium);
        expect(padding.interpolateWith(second), 16.0);
      },
    );

    testWidgets(
      'interpolate reports the missing scope while explicit reads still work',
      (tester) async {
        const inputKey = ValueKey<String>('outside');
        await tester.pumpWidget(const SizedBox(key: inputKey));
        final context = tester.element(find.byKey(inputKey));

        expect(
          () => padding.interpolate(context),
          throwsA(
            isA<FlutterError>().having(
              (error) => error.toString(),
              'message',
              contains('No ResponsiveWindow found in context.'),
            ),
          ),
        );
        final data = dataForWidth(720);
        expect(padding.resolveFor(data.category), 16);
        expect(padding.resolveWith(data), 16);
        expect(padding.interpolateWith(data), 20.0);
      },
    );
  });

  group('ResponsiveWindowBuilder', () {
    test(
      'exposes default transition duration',
      () {
        expect(
          ResponsiveWindowBuilder.defaultTransitionDuration,
          const Duration(milliseconds: 220),
        );
      },
    );

    testWidgets(
      'builds the compact builder',
      (tester) async {
        await tester.pumpWidget(
          constrainedResponsiveWindow(
            width: 500,
            height: 500,
            child: ResponsiveWindowBuilder(
              compact: (context, data) {
                return const Text('compact');
              },
            ),
          ),
        );

        expect(find.text('compact'), findsOneWidget);
      },
    );

    testWidgets(
      'builds the exact configured builder for each category',
      (tester) async {
        Future<void> pumpForWidth(double width) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width + 100, 700);

          await tester.pumpWidget(
            constrainedResponsiveWindow(
              width: width,
              height: 500,
              child: ResponsiveWindowBuilder(
                compact: (context, data) {
                  return const Text('compact');
                },
                medium: (context, data) {
                  return const Text('medium');
                },
                expanded: (context, data) {
                  return const Text('expanded');
                },
                large: (context, data) {
                  return const Text('large');
                },
                extraLarge: (context, data) {
                  return const Text('extraLarge');
                },
              ),
            ),
          );
        }

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        await pumpForWidth(500);
        expect(find.text('compact'), findsOneWidget);

        await pumpForWidth(700);
        expect(find.text('medium'), findsOneWidget);

        await pumpForWidth(900);
        expect(find.text('expanded'), findsOneWidget);

        await pumpForWidth(1300);
        expect(find.text('large'), findsOneWidget);

        await pumpForWidth(1700);
        expect(find.text('extraLarge'), findsOneWidget);
      },
    );

    testWidgets(
      'falls back to the nearest smaller configured builder',
      (tester) async {
        Future<void> pumpForWidth(double width) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width + 100, 700);

          await tester.pumpWidget(
            constrainedResponsiveWindow(
              width: width,
              height: 500,
              child: ResponsiveWindowBuilder(
                compact: (context, data) {
                  return const Text('compact');
                },
                medium: (context, data) {
                  return const Text('medium');
                },
                large: (context, data) {
                  return const Text('large');
                },
              ),
            ),
          );
        }

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        await pumpForWidth(500);
        expect(find.text('compact'), findsOneWidget);

        await pumpForWidth(700);
        expect(find.text('medium'), findsOneWidget);

        await pumpForWidth(900);
        expect(find.text('medium'), findsOneWidget);

        await pumpForWidth(1300);
        expect(find.text('large'), findsOneWidget);

        await pumpForWidth(1700);
        expect(find.text('large'), findsOneWidget);
      },
    );

    testWidgets(
      'passes ResponsiveWindowData to the selected builder',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1000, 700);

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        late ResponsiveWindowData builderData;

        await tester.pumpWidget(
          constrainedResponsiveWindow(
            width: 900,
            height: 500,
            child: ResponsiveWindowBuilder(
              compact: (context, data) {
                builderData = data;

                return const Text('compact');
              },
              expanded: (context, data) {
                builderData = data;

                return const Text('expanded');
              },
            ),
          ),
        );

        expect(find.text('expanded'), findsOneWidget);
        expect(builderData.width, 900);
        expect(builderData.height, 500);
        expect(builderData.category, ResponsiveWindowCategory.expanded);
        expect(builderData.aspect, ResponsiveWindowAspect.landscape);
      },
    );

    testWidgets(
      'preserves compatible local state when the non-animated builder changes category',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 700,
          height: 500,
          child: ResponsiveWindowBuilder(
            compact: (context, data) =>
                const _StatefulCounter(label: 'compact'),
            medium: (context, data) => const _StatefulCounter(label: 'medium'),
          ),
        );

        expect(find.text('medium: 0'), findsOneWidget);

        await tester.tap(find.text('medium: 0'));
        await tester.pump();
        expect(find.text('medium: 1'), findsOneWidget);

        harnessKey.currentState!.update(width: 500);
        await tester.pump();

        // Without AnimatedSwitcher or distinct keys, Flutter reuses the State
        // because both selected widgets have the same type and key.
        expect(find.text('medium: 1'), findsNothing);
        expect(find.text('compact: 1'), findsOneWidget);
      },
    );
  });

  group('ResponsiveWindowBuilder.animated', () {
    testWidgets(
      'builds the resolved responsive builder',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1000, 700);

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        await tester.pumpWidget(
          constrainedResponsiveWindow(
            width: 900,
            height: 500,
            child: ResponsiveWindowBuilder.animated(
              compact: (context, data) {
                return const Text('compact');
              },
              expanded: (context, data) {
                return const Text('expanded');
              },
            ),
          ),
        );

        expect(find.text('expanded'), findsOneWidget);
      },
    );

    testWidgets(
      'does not create an animated transition when fallback builder is unchanged',
      (tester) async {
        Future<void> pumpForWidth(double width) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width + 100, 700);

          await tester.pumpWidget(
            constrainedResponsiveWindow(
              width: width,
              height: 500,
              child: ResponsiveWindowBuilder.animated(
                duration: const Duration(seconds: 1),
                compact: (context, data) {
                  return const Text('compact');
                },
                medium: (context, data) {
                  return const Text('medium');
                },
              ),
            ),
          );
        }

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        await pumpForWidth(1700);
        expect(find.text('medium'), findsOneWidget);

        await pumpForWidth(1300);
        await tester.pump();

        expect(find.text('medium'), findsOneWidget);
        expect(find.text('compact'), findsNothing);
      },
    );

    testWidgets(
      'starts transitions only when the resolved responsive category changes',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();
        int outgoingChildren = 0;

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 1700,
          height: 500,
          child: ResponsiveWindowBuilder.animated(
            duration: const Duration(milliseconds: 300),
            layoutBuilder: (currentChild, previousChildren) {
              outgoingChildren = previousChildren.length;

              return AnimatedSwitcher.defaultLayoutBuilder(
                currentChild,
                previousChildren,
              );
            },
            compact: (context, data) => const Text('compact'),
            medium: (context, data) => const Text('medium'),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('medium'), findsOneWidget);
        expect(outgoingChildren, 0);

        // Both extraLarge and large resolve to the medium builder.
        harnessKey.currentState!.update(width: 1300);
        await tester.pump();

        expect(find.text('medium'), findsOneWidget);
        expect(outgoingChildren, 0);

        // Compact resolves to a different builder and starts a transition.
        harnessKey.currentState!.update(width: 500);
        await tester.pump();

        expect(find.text('compact'), findsOneWidget);
        expect(find.text('medium'), findsOneWidget);
        expect(outgoingChildren, 1);

        // The outgoing builder is removed after the transition completes.
        await tester.pumpAndSettle();

        expect(find.text('compact'), findsOneWidget);
        expect(find.text('medium'), findsNothing);
        expect(outgoingChildren, 0);
      },
    );

    testWidgets(
      'creates an animated transition when resolved builder changes',
      (tester) async {
        Future<void> pumpForWidth(double width) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width + 100, 700);

          await tester.pumpWidget(
            constrainedResponsiveWindow(
              width: width,
              height: 500,
              child: ResponsiveWindowBuilder.animated(
                duration: const Duration(seconds: 1),
                compact: (context, data) {
                  return const Text('compact');
                },
                medium: (context, data) {
                  return const Text('medium');
                },
              ),
            ),
          );
        }

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        await pumpForWidth(700);
        expect(find.text('medium'), findsOneWidget);

        await pumpForWidth(500);
        await tester.pump();

        expect(find.text('medium'), findsOneWidget);
        expect(find.text('compact'), findsOneWidget);

        await tester.pumpAndSettle();

        expect(find.text('medium'), findsNothing);
        expect(find.text('compact'), findsOneWidget);
      },
    );

    testWidgets(
      'updates animated builder data without switching resolved category',
      (tester) async {
        final harnessKey = GlobalKey<_WindowHarnessState>();

        await _pumpHarness(
          tester,
          key: harnessKey,
          width: 900,
          height: 600,
          child: ResponsiveWindowBuilder.animated(
            duration: const Duration(milliseconds: 300),
            compact: (context, data) => const Text('compact'),
            expanded: (context, data) =>
                Text('expanded: ${data.width.toStringAsFixed(1)}'),
          ),
        );

        expect(find.text('expanded: 900.0'), findsOneWidget);
        harnessKey.currentState!.update(width: 950);
        await tester.pump();

        expect(find.text('expanded: 950.0'), findsOneWidget);
        expect(find.text('expanded: 900.0'), findsNothing);
        expect(find.text('compact'), findsNothing);
      },
    );

    testWidgets(
      'does not preserve local state when resolved builder changes',
      (tester) async {
        Future<void> pumpForWidth(double width) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width + 100, 700);

          await tester.pumpWidget(
            constrainedResponsiveWindow(
              width: width,
              height: 500,
              child: ResponsiveWindowBuilder.animated(
                duration: const Duration(milliseconds: 200),
                compact: (context, data) {
                  return const _StatefulCounter(label: 'compact');
                },
                medium: (context, data) {
                  return const _StatefulCounter(label: 'medium');
                },
              ),
            ),
          );
        }

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        await pumpForWidth(700);
        expect(find.text('medium: 0'), findsOneWidget);

        await tester.tap(find.text('medium: 0'));
        await tester.pump();

        expect(find.text('medium: 1'), findsOneWidget);

        await pumpForWidth(500);
        await tester.pump();

        expect(find.text('medium: 1'), findsOneWidget);
        expect(find.text('compact: 0'), findsOneWidget);

        await tester.pumpAndSettle();

        expect(find.text('medium: 1'), findsNothing);
        expect(find.text('compact: 0'), findsOneWidget);
      },
    );

    testWidgets(
      'preserves local state when resolved fallback builder is unchanged',
      (tester) async {
        Future<void> pumpForWidth(double width) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width + 100, 700);

          await tester.pumpWidget(
            constrainedResponsiveWindow(
              width: width,
              height: 500,
              child: ResponsiveWindowBuilder.animated(
                duration: const Duration(milliseconds: 200),
                compact: (context, data) {
                  return const _StatefulCounter(label: 'compact');
                },
                medium: (context, data) {
                  return const _StatefulCounter(label: 'medium');
                },
              ),
            ),
          );
        }

        addTearDown(() {
          tester.view.resetDevicePixelRatio();
          tester.view.resetPhysicalSize();
        });

        await pumpForWidth(1700);
        expect(find.text('medium: 0'), findsOneWidget);

        await tester.tap(find.text('medium: 0'));
        await tester.pump();

        expect(find.text('medium: 1'), findsOneWidget);

        await pumpForWidth(1300);
        await tester.pump();

        expect(find.text('medium: 1'), findsOneWidget);
        expect(find.text('compact: 0'), findsNothing);
      },
    );
  });

  group('ResponsiveWindowBuilder layout identity', () {
    testWidgets(
      'a non-animated branch with a different key gets fresh local state',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        await _pumpHarness(
          tester,
          key: key,
          width: 500,
          height: 500,
          child: ResponsiveWindowBuilder(
            compact: (context, data) => const _StatefulCounter(
              key: ValueKey<String>('list'),
              label: 'list',
            ),
            expanded: (context, data) => const _StatefulCounter(
              key: ValueKey<String>('grid'),
              label: 'grid',
            ),
          ),
        );
        await tester.tap(find.text('list: 0'));
        await tester.pump();
        expect(find.text('list: 1'), findsOneWidget);

        key.currentState!.update(width: 900);
        await tester.pump();
        expect(find.text('list: 1'), findsNothing);
        expect(find.text('grid: 0'), findsOneWidget);
        expect(find.byType(AnimatedSwitcher), findsNothing);
      },
    );

    testWidgets(
      'different resolved categories animate even with one shared callback',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        Widget layout(BuildContext context, ResponsiveWindowData data) {
          return Text(data.category.name);
        }

        await _pumpHarness(
          tester,
          key: key,
          width: 500,
          height: 400,
          child: ResponsiveWindowBuilder.animated(
            compact: layout,
            medium: layout,
          ),
        );

        key.currentState!.update(width: 600);
        await tester.pump();
        expect(find.text('compact'), findsOneWidget);
        expect(find.text('medium'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.text('compact'), findsNothing);
        expect(find.text('medium'), findsOneWidget);
      },
    );

    testWidgets(
      'replacing a callback within one resolved category updates in place',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final changed = ValueNotifier<bool>(false);
        addTearDown(changed.dispose);
        await _pumpHarness(
          tester,
          key: key,
          width: 700,
          height: 400,
          child: ValueListenableBuilder<bool>(
            valueListenable: changed,
            builder: (context, updated, child) {
              return ResponsiveWindowBuilder.animated(
                compact: updated
                    ? (context, data) => const Text('new')
                    : (context, data) => const Text('old'),
              );
            },
          ),
        );
        expect(find.text('old'), findsOneWidget);
        changed.value = true;
        await tester.pump();
        expect(find.text('new'), findsOneWidget);
        expect(find.text('old'), findsNothing);
      },
    );

    testWidgets(
      'adding a nearer fallback animates even when the width stays fixed',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        final enableRail = ValueNotifier<bool>(false);
        addTearDown(enableRail.dispose);
        await _pumpHarness(
          tester,
          key: key,
          width: 1300,
          height: 650,
          child: ValueListenableBuilder<bool>(
            valueListenable: enableRail,
            builder: (context, enabled, child) {
              return ResponsiveWindowBuilder.animated(
                compact: (context, data) => const Text('bottom bar'),
                expanded:
                    enabled ? (context, data) => const Text('rail') : null,
              );
            },
          ),
        );

        expect(find.text('bottom bar'), findsOneWidget);
        enableRail.value = true;
        await tester.pump();
        expect(find.text('bottom bar'), findsOneWidget);
        expect(find.text('rail'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.text('bottom bar'), findsNothing);
        expect(find.text('rail'), findsOneWidget);
      },
    );

    testWidgets(
      'rapid changes and a return to the first layout leave one active child',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        await _pumpHarness(
          tester,
          key: key,
          width: 500,
          height: 500,
          child: ResponsiveWindowBuilder.animated(
            duration: const Duration(milliseconds: 400),
            compact: (context, data) => const Text('compact'),
            medium: (context, data) => const Text('medium'),
            expanded: (context, data) => const Text('expanded'),
          ),
        );

        for (final width in const <double>[700, 900, 500]) {
          key.currentState!.update(width: width);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
          expect(tester.takeException(), isNull);
        }

        await tester.pumpAndSettle();
        expect(find.text('compact'), findsOneWidget);
        expect(find.text('medium'), findsNothing);
        expect(find.text('expanded'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'custom durations, curves and transitions reach the switcher',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        const incoming = Duration(milliseconds: 600);
        const outgoing = Duration(milliseconds: 150);

        await _pumpHarness(
          tester,
          key: key,
          width: 500,
          height: 500,
          child: ResponsiveWindowBuilder.animated(
            duration: incoming,
            reverseDuration: outgoing,
            switchInCurve: Curves.easeIn,
            switchOutCurve: Curves.easeOut,
            transitionBuilder: (child, animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            compact: (context, data) => const Text('compact'),
            medium: (context, data) => const Text('medium'),
          ),
        );

        final switcher = tester.widget<AnimatedSwitcher>(
          find.byType(AnimatedSwitcher),
        );
        expect(switcher.duration, incoming);
        expect(switcher.reverseDuration, outgoing);
        expect(switcher.switchInCurve, Curves.easeIn);
        expect(switcher.switchOutCurve, Curves.easeOut);

        key.currentState!.update(width: 700);
        await tester.pump();
        expect(find.byType(ScaleTransition), findsNWidgets(2));
        await tester.pumpAndSettle();
        expect(find.byType(ScaleTransition), findsOneWidget);
        expect(find.text('medium'), findsOneWidget);
        expect(find.text('compact'), findsNothing);
      },
    );

    for (final ignoreOutgoing in [false, true]) {
      testWidgets(
        ignoreOutgoing
            ? 'a custom layout can block taps only on outgoing children'
            : 'an uncovered outgoing control can receive taps during a fade',
        (tester) async {
          final key = GlobalKey<_WindowHarnessState>();
          final taps = <String>[];

          Widget control(String label, Alignment alignment) {
            return Align(
              alignment: alignment,
              child: GestureDetector(
                key: ValueKey<String>(label),
                behavior: HitTestBehavior.opaque,
                onTap: () => taps.add(label),
                child: const SizedBox(width: 64, height: 64),
              ),
            );
          }

          Widget currentOnly(Widget? current, List<Widget> previous) {
            return Stack(
              alignment: Alignment.center,
              children: [
                for (final child in previous)
                  IgnorePointer(key: child.key, child: child),
                if (current != null)
                  IgnorePointer(
                    key: current.key,
                    ignoring: false,
                    child: current,
                  ),
              ],
            );
          }

          await _pumpHarness(
            tester,
            key: key,
            width: 500,
            height: 300,
            child: ResponsiveWindowBuilder.animated(
              duration: const Duration(milliseconds: 400),
              layoutBuilder: ignoreOutgoing
                  ? currentOnly
                  : AnimatedSwitcher.defaultLayoutBuilder,
              compact: (context, data) => control('old', Alignment.centerLeft),
              medium: (context, data) => control('new', Alignment.centerRight),
            ),
          );
          key.currentState!.update(width: 700);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          final outgoing = find.byKey(const ValueKey<String>('old'));
          final incoming = find.byKey(const ValueKey<String>('new'));
          expect(outgoing, findsOneWidget);
          expect(incoming, findsOneWidget);
          await tester.tapAt(tester.getCenter(outgoing));
          await tester.tap(incoming);
          expect(taps, [if (!ignoreOutgoing) 'old', 'new']);

          await tester.pumpAndSettle();
          expect(outgoing, findsNothing);
          expect(incoming, findsOneWidget);
        },
      );
    }

    testWidgets(
      'a custom layout excludes outgoing content from focus and semantics',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        const panelsKey = ValueKey<String>('panels');
        final oldFocus = FocusNode();
        final newFocus = FocusNode();
        addTearDown(oldFocus.dispose);
        addTearDown(newFocus.dispose);

        Widget panel(String label, FocusNode node) {
          return Focus(
            focusNode: node,
            child: Semantics(
              container: true,
              label: label,
              child: const SizedBox.square(dimension: 40),
            ),
          );
        }

        // Keep each wrapper keyed while the current child becomes outgoing.
        Widget wrap(Widget child, {required bool outgoing}) {
          return ExcludeFocus(
            key: child.key,
            excluding: outgoing,
            child: ExcludeSemantics(
              excluding: outgoing,
              child: IgnorePointer(ignoring: outgoing, child: child),
            ),
          );
        }

        final layout = ResponsiveWindowBuilder.animated(
          duration: const Duration(milliseconds: 400),
          compact: (context, data) => panel('Old panel', oldFocus),
          medium: (context, data) => panel('New panel', newFocus),
          layoutBuilder: (current, previous) => Stack(
            children: [
              for (final child in previous) wrap(child, outgoing: true),
              if (current != null) wrap(current, outgoing: false),
            ],
          ),
        );

        // Inspect the accessible subtree while both panels are still mounted.
        List<String> panelLabels() {
          final panels = tester.renderObject(find.byKey(panelsKey));
          final root = panels.debugSemantics;
          expect(root, isNotNull, reason: 'Missing panel semantics root.');
          final labels = <String>[];

          bool collect(SemanticsNode node) {
            if (node.label.isNotEmpty) {
              labels.add(node.label);
            }
            node.visitChildren(collect);
            return true;
          }

          collect(root!);
          return labels;
        }

        final outgoingPanel = find.byWidgetPredicate(
          (widget) => widget is Focus && widget.focusNode == oldFocus,
        );
        await _pumpHarness(
          tester,
          key: key,
          width: 500,
          height: 400,
          child: FocusScope(
            child: Semantics(
              key: panelsKey,
              container: true,
              explicitChildNodes: true,
              child: layout,
            ),
          ),
        );
        oldFocus.requestFocus();
        await tester.pumpAndSettle();
        expect(oldFocus.hasPrimaryFocus, isTrue);
        expect(panelLabels(), ['Old panel']);

        key.currentState!.update(width: 650);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(outgoingPanel, findsOneWidget);
        expect(oldFocus.canRequestFocus, isFalse);
        expect(panelLabels(), ['New panel']);

        newFocus.requestFocus();
        await tester.pump();
        expect(newFocus.hasPrimaryFocus, isTrue);
        expect(outgoingPanel, findsOneWidget);

        await tester.pumpAndSettle();
        expect(outgoingPanel, findsNothing);
        expect(newFocus.hasPrimaryFocus, isTrue);
        expect(panelLabels(), ['New panel']);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'removing an animating layout leaves no active ticker or exception',
      (tester) async {
        final key = GlobalKey<_WindowHarnessState>();
        await _pumpHarness(
          tester,
          key: key,
          width: 500,
          height: 500,
          child: ResponsiveWindowBuilder.animated(
            duration: const Duration(seconds: 1),
            compact: (context, data) => const Text('compact'),
            medium: (context, data) => const Text('medium'),
          ),
        );
        key.currentState!.update(width: 700);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('medium'), findsOneWidget);
        expect(find.text('compact'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(find.byType(AnimatedSwitcher), findsNothing);
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Example navigation', () {
    testWidgets(
      'the selected page survives a round trip across 840',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(820, 900);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ResponsiveWindow(child: example.App()),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(NavigationDestination).at(1));
        await tester.pumpAndSettle();

        int barIndex() {
          final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
          return bar.selectedIndex;
        }

        int? railIndex() {
          return tester
              .widget<NavigationRail>(find.byType(NavigationRail))
              .selectedIndex;
        }

        expect(barIndex(), 1);
        expect(find.text('ResponsiveWindowBuilder'), findsOneWidget);

        tester.view.physicalSize = const Size(840, 900);
        await tester.pumpAndSettle();
        expect(find.byType(NavigationBar), findsNothing);
        expect(railIndex(), 1);
        expect(find.text('ResponsiveWindowBuilder'), findsOneWidget);

        await tester.tap(find.text('Animated'));
        await tester.pumpAndSettle();
        expect(railIndex(), 2);
        expect(find.text('ResponsiveWindowBuilder.animated'), findsOneWidget);

        tester.view.physicalSize = const Size(839, 900);
        await tester.pumpAndSettle();
        expect(find.byType(NavigationRail), findsNothing);
        expect(barIndex(), 2);
        expect(find.text('ResponsiveWindowBuilder.animated'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}

// Each bit toggles one optional category. Non-monotonic values make accidental
// sorting by value or selection of the wrong interval visible.
ResponsiveWindowValue<double> _valuesForMask(int mask) {
  return ResponsiveWindowValue<double>(
    compact: 12,
    medium: (mask & 1) != 0 ? 20.0 : null,
    expanded: (mask & 2) != 0 ? -4.0 : null,
    large: (mask & 4) != 0 ? 32.0 : null,
    extraLarge: (mask & 8) != 0 ? 16.0 : null,
  );
}

// Expected points are explicit, independent of categoryForWidth and resolveFor.
List<({double width, double value})> _pointsForMask(int mask) {
  return [
    (width: 0.0, value: 12.0),
    if ((mask & 1) != 0) (width: 600.0, value: 20.0),
    if ((mask & 2) != 0) (width: 840.0, value: -4.0),
    if ((mask & 4) != 0) (width: 1200.0, value: 32.0),
    if ((mask & 8) != 0) (width: 1600.0, value: 16.0),
  ];
}

class _StatefulCounter extends StatefulWidget {
  const _StatefulCounter({
    super.key,
    required this.label,
  });

  final String label;

  @override
  State<_StatefulCounter> createState() => _StatefulCounterState();
}

class _StatefulCounterState extends State<_StatefulCounter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _count++;
        });
      },
      child: Text('${widget.label}: $_count'),
    );
  }
}

/// Counts inherited notifications and records the most recently resolved value.
final class _DependencyCounter {
  int changes = 0;
  int builds = 0;
  Object? value;
}

/// Calls [read] from build while keeping the element mounted across resizes.
class _DependencyProbe extends StatefulWidget {
  const _DependencyProbe({
    super.key,
    required this.counter,
    required this.read,
  });

  final _DependencyCounter counter;
  final Object? Function(BuildContext) read;

  @override
  State<_DependencyProbe> createState() => _DependencyProbeState();
}

class _DependencyProbeState extends State<_DependencyProbe> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.counter.changes++;
  }

  @override
  Widget build(BuildContext context) {
    widget.counter.builds++;
    widget.counter.value = widget.read(context);
    return const SizedBox();
  }
}

/// Updates only the constraints while reusing the exact same [child] instance.
class _WindowHarness extends StatefulWidget {
  const _WindowHarness({
    super.key,
    required this.width,
    required this.height,
    required this.child,
  }) : breakpoints = ResponsiveWindowBreakpoints.material3;

  final double width;
  final double height;
  final Widget child;
  final ResponsiveWindowBreakpoints breakpoints;

  @override
  State<_WindowHarness> createState() => _WindowHarnessState();
}

class _WindowHarnessState extends State<_WindowHarness> {
  late double _width = widget.width;
  late double _height = widget.height;
  late ResponsiveWindowBreakpoints _breakpoints = widget.breakpoints;

  void update({
    double? width,
    double? height,
    ResponsiveWindowBreakpoints? breakpoints,
  }) {
    setState(() {
      _width = width ?? _width;
      _height = height ?? _height;
      _breakpoints = breakpoints ?? _breakpoints;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(
          width: _width,
          height: _height,
          child: ResponsiveWindow(
            breakpoints: _breakpoints,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

Future<void> _pumpHarness(
  WidgetTester tester, {
  required GlobalKey<_WindowHarnessState> key,
  required double width,
  required double height,
  required Widget child,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(2400, 1800);

  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    _WindowHarness(
      key: key,
      width: width,
      height: height,
      child: child,
    ),
  );
}
