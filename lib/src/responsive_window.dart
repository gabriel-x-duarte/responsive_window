import 'package:flutter/widgets.dart';

/// Represents the responsive category for the available window width.
///
/// This follows the compact, medium, expanded, large, and extra-large width
/// breakpoint names from Material Design 3.
///
/// It does not identify the physical device type. Device examples from Material
/// Design 3 are common examples for each width range, not runtime device
/// detection.
///
/// The width ranges documented for each value refer to the default
/// [ResponsiveWindowBreakpoints.material3] breakpoints. Custom breakpoints can
/// change the actual width range represented by each category.
///
/// Declaration order determines comparisons, fallback resolution, and the
/// order of interpolation points, from the smallest width to the largest.
enum ResponsiveWindowCategory {
  /// Compact width.
  ///
  /// With the default breakpoints, represents widths under 600 logical pixels.
  /// Commonly associated with phones in portrait orientation.
  compact,

  /// Medium width.
  ///
  /// With the default breakpoints, represents widths from 600 to below 840
  /// logical pixels. Commonly associated with tablets in portrait orientation
  /// and unfolded foldables in portrait orientation.
  medium,

  /// Expanded width.
  ///
  /// With the default breakpoints, represents widths from 840 to below 1200
  /// logical pixels. Commonly associated with phones in landscape orientation,
  /// tablets in landscape orientation, unfolded foldables in landscape
  /// orientation, and desktop windows.
  expanded,

  /// Large width.
  ///
  /// With the default breakpoints, represents widths from 1200 to below 1600
  /// logical pixels. Commonly associated with desktop windows.
  large,

  /// Extra-large width.
  ///
  /// With the default breakpoints, represents widths of 1600 logical pixels and
  /// above. Commonly associated with desktop windows and ultra-wide monitors.
  extraLarge;

  /// Whether this category is equal to or larger than [minimumCategory].
  bool isAtLeast(ResponsiveWindowCategory minimumCategory) {
    return index >= minimumCategory.index;
  }

  /// Whether this category is equal to or smaller than [maximumCategory].
  bool isAtMost(ResponsiveWindowCategory maximumCategory) {
    return index <= maximumCategory.index;
  }

  /// Whether this category is between [minimumCategory] and [maximumCategory],
  /// including both endpoints.
  ///
  /// Returns false if [minimumCategory] is larger than [maximumCategory].
  bool isBetween(
    ResponsiveWindowCategory minimumCategory,
    ResponsiveWindowCategory maximumCategory,
  ) {
    return isAtLeast(minimumCategory) && isAtMost(maximumCategory);
  }
}

/// Represents the geometric aspect of the current responsive window scope.
///
/// This is based only on the current [ResponsiveWindowData.width] and
/// [ResponsiveWindowData.height]. It does not identify the physical device
/// orientation.
enum ResponsiveWindowAspect {
  /// Indicates that the current width is greater than the current height.
  landscape,

  /// Indicates that the current height is greater than the current width.
  portrait,

  /// Indicates that the current width and height are equal.
  square,
}

/// Width breakpoints used to classify the available responsive app window size.
@immutable
final class ResponsiveWindowBreakpoints {
  /// Creates width breakpoints for responsive category classification.
  ///
  /// The upper bounds must be finite, positive, and strictly increasing.
  /// This constructor checks these conditions with assertions. Use
  /// [ResponsiveWindowBreakpoints.validated] for runtime configuration
  /// that must also be checked in release builds.
  const ResponsiveWindowBreakpoints({
    required this.compact,
    required this.medium,
    required this.expanded,
    required this.large,
  })  : assert(
          large < double.infinity,
          'Breakpoints must be finite values.',
        ),
        assert(
          compact > 0,
          'Breakpoints must be greater than 0.',
        ),
        assert(
          compact < medium && medium < expanded && expanded < large,
          'Breakpoints must be ordered from smallest to largest.',
        );

  /// Creates breakpoints and checks all four bounds in every build mode.
  ///
  /// Use this factory for values loaded from a file or a remote service.
  /// Throws an [ArgumentError] if a bound is not finite, is not positive,
  /// or is less than or equal to the preceding bound.
  factory ResponsiveWindowBreakpoints.validated({
    required double compact,
    required double medium,
    required double expanded,
    required double large,
  }) {
    // Check each bound before calling the const constructor so callers
    // receive the same ArgumentError with assertions enabled or disabled.
    void checkBound(String name, double value, double lowerBound) {
      if (!value.isFinite || value <= lowerBound) {
        throw ArgumentError.value(
          value,
          name,
          'Must be finite and greater than $lowerBound.',
        );
      }
    }

    checkBound('compact', compact, 0);
    checkBound('medium', medium, compact);
    checkBound('expanded', expanded, medium);
    checkBound('large', large, expanded);

    return ResponsiveWindowBreakpoints(
      compact: compact,
      medium: medium,
      expanded: expanded,
      large: large,
    );
  }

  /// Material Design 3-inspired default width breakpoints.
  static const ResponsiveWindowBreakpoints material3 =
      ResponsiveWindowBreakpoints(
    compact: 600,
    medium: 840,
    expanded: 1200,
    large: 1600,
  );

  /// The upper width boundary for [ResponsiveWindowCategory.compact].
  ///
  /// Widths smaller than this value are classified as
  /// [ResponsiveWindowCategory.compact].
  final double compact;

  /// The upper width boundary for [ResponsiveWindowCategory.medium].
  ///
  /// Widths greater than or equal to [compact] and smaller than [medium] are
  /// classified as [ResponsiveWindowCategory.medium].
  final double medium;

  /// The upper width boundary for [ResponsiveWindowCategory.expanded].
  ///
  /// Widths greater than or equal to [medium] and smaller than [expanded] are
  /// classified as [ResponsiveWindowCategory.expanded].
  final double expanded;

  /// The upper width boundary for [ResponsiveWindowCategory.large].
  ///
  /// Widths greater than or equal to [expanded] and smaller than [large] are
  /// classified as [ResponsiveWindowCategory.large]. Widths greater than or
  /// equal to [large] are classified as [ResponsiveWindowCategory.extraLarge].
  final double large;

  /// Returns the responsive category for the given [width].
  ///
  /// Use a finite, non-negative width in logical pixels for layout decisions.
  ResponsiveWindowCategory categoryForWidth(double width) {
    if (width < compact) return ResponsiveWindowCategory.compact;
    if (width < medium) return ResponsiveWindowCategory.medium;
    if (width < expanded) return ResponsiveWindowCategory.expanded;
    if (width < large) return ResponsiveWindowCategory.large;
    return ResponsiveWindowCategory.extraLarge;
  }

  // Interpolation starts at width zero for compact. Each later category
  // starts at the previous category's upper bound.
  double _lowerBoundFor(ResponsiveWindowCategory category) {
    return switch (category) {
      ResponsiveWindowCategory.compact => 0.0,
      ResponsiveWindowCategory.medium => compact,
      ResponsiveWindowCategory.expanded => medium,
      ResponsiveWindowCategory.large => expanded,
      ResponsiveWindowCategory.extraLarge => large,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResponsiveWindowBreakpoints &&
          runtimeType == other.runtimeType &&
          compact == other.compact &&
          medium == other.medium &&
          expanded == other.expanded &&
          large == other.large;

  @override
  int get hashCode => Object.hash(
        compact,
        medium,
        expanded,
        large,
      );

  @override
  String toString() {
    return 'ResponsiveWindowBreakpoints('
        'compact: $compact, '
        'medium: $medium, '
        'expanded: $expanded, '
        'large: $large'
        ')';
  }
}

/// Immutable layout data for the current responsive window scope.
///
/// Use [ResponsiveWindow.of] or [ResponsiveWindow.maybeOf] to read the data
/// from the nearest scope.
@immutable
final class ResponsiveWindowData {
  /// Creates responsive layout data for the current window scope.
  ///
  /// For layout classification, supply finite, non-negative dimensions in
  /// logical pixels. This constructor stores the supplied values unchanged.
  const ResponsiveWindowData({
    required this.width,
    required this.height,
    required this.breakpoints,
  });

  /// The maximum width available to the current window scope.
  final double width;

  /// The maximum height available to the current window scope.
  final double height;

  /// The breakpoints used to classify the current available width.
  final ResponsiveWindowBreakpoints breakpoints;

  /// The upper width boundary for [ResponsiveWindowCategory.compact].
  ///
  /// Widths smaller than this value are classified as
  /// [ResponsiveWindowCategory.compact].
  double get compactBreakpoint => breakpoints.compact;

  /// The upper width boundary for [ResponsiveWindowCategory.medium].
  ///
  /// Widths greater than or equal to [compactBreakpoint] and smaller than
  /// [mediumBreakpoint] are classified as [ResponsiveWindowCategory.medium].
  double get mediumBreakpoint => breakpoints.medium;

  /// The upper width boundary for [ResponsiveWindowCategory.expanded].
  ///
  /// Widths greater than or equal to [mediumBreakpoint] and smaller than
  /// [expandedBreakpoint] are classified as [ResponsiveWindowCategory.expanded].
  double get expandedBreakpoint => breakpoints.expanded;

  /// The upper width boundary for [ResponsiveWindowCategory.large].
  ///
  /// Widths greater than or equal to [expandedBreakpoint] and smaller than
  /// [largeBreakpoint] are classified as [ResponsiveWindowCategory.large].
  /// Widths greater than or equal to [largeBreakpoint] are classified as
  /// [ResponsiveWindowCategory.extraLarge].
  double get largeBreakpoint => breakpoints.large;

  /// The current window scope size as a Flutter [Size].
  Size get size => Size(width, height);

  /// The geometric aspect of the current responsive window scope.
  ///
  /// This is based on the current [width] and [height]. It does not identify the
  /// physical device orientation.
  ResponsiveWindowAspect get aspect {
    if (width > height) return ResponsiveWindowAspect.landscape;
    if (height > width) return ResponsiveWindowAspect.portrait;
    return ResponsiveWindowAspect.square;
  }

  /// Whether the current width is greater than the current height.
  bool get isLandscape => aspect == ResponsiveWindowAspect.landscape;

  /// Whether the current height is greater than the current width.
  bool get isPortrait => aspect == ResponsiveWindowAspect.portrait;

  /// Whether the current width and height are equal.
  bool get isSquare => aspect == ResponsiveWindowAspect.square;

  /// The responsive category for the current width.
  ResponsiveWindowCategory get category => breakpoints.categoryForWidth(width);

  /// Whether the current category is [ResponsiveWindowCategory.compact].
  bool get isCompact => category == ResponsiveWindowCategory.compact;

  /// Whether the current category is [ResponsiveWindowCategory.medium].
  bool get isMedium => category == ResponsiveWindowCategory.medium;

  /// Whether the current category is [ResponsiveWindowCategory.expanded].
  bool get isExpanded => category == ResponsiveWindowCategory.expanded;

  /// Whether the current category is [ResponsiveWindowCategory.large].
  bool get isLarge => category == ResponsiveWindowCategory.large;

  /// Whether the current category is [ResponsiveWindowCategory.extraLarge].
  bool get isExtraLarge => category == ResponsiveWindowCategory.extraLarge;

  /// Whether the current category is equal to or larger than [minimumCategory].
  bool isAtLeast(ResponsiveWindowCategory minimumCategory) {
    return category.isAtLeast(minimumCategory);
  }

  /// Whether the current category is equal to or smaller than [maximumCategory].
  bool isAtMost(ResponsiveWindowCategory maximumCategory) {
    return category.isAtMost(maximumCategory);
  }

  /// Whether the current category is between [minimumCategory] and
  /// [maximumCategory], including both endpoints.
  ///
  /// Returns false if [minimumCategory] is larger than [maximumCategory].
  bool isBetween(
    ResponsiveWindowCategory minimumCategory,
    ResponsiveWindowCategory maximumCategory,
  ) {
    return category.isBetween(minimumCategory, maximumCategory);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResponsiveWindowData &&
          runtimeType == other.runtimeType &&
          width == other.width &&
          height == other.height &&
          breakpoints == other.breakpoints;

  @override
  int get hashCode => Object.hash(
        width,
        height,
        breakpoints,
      );

  @override
  String toString() {
    return 'ResponsiveWindowData('
        'width: $width, '
        'height: $height, '
        'category: $category, '
        'aspect: $aspect, '
        'breakpoints: $breakpoints'
        ')';
  }
}

// Identifies which changes in window data should notify a dependent widget.
enum _WindowDependency { category, aspect, interpolation }

// Provides window data to descendant widgets and tracks what each one reads.
// For example, a widget that displays the width needs updates as the window
// resizes. A widget that reads only the category receives an update from
// this provider when the width or breakpoints change that category.
class _ResponsiveWindowProvider extends InheritedModel<_WindowDependency> {
  const _ResponsiveWindowProvider({
    required this.windowData,
    required super.child,
  });

  // The dimensions and breakpoints used for every lookup in this scope.
  final ResponsiveWindowData windowData;

  // Returns the nearest provider, or null if the context has no scope.
  static _ResponsiveWindowProvider? maybeOf(
    BuildContext context, {
    _WindowDependency? dependency,
  }) {
    return InheritedModel.inheritFrom<_ResponsiveWindowProvider>(
      context,
      // InheritedModel uses null to subscribe to all changes in this scope.
      aspect: dependency,
    );
  }

  // Compare the data by value. Recreating equivalent breakpoints alone
  // should not notify any widget.
  @override
  bool updateShouldNotify(_ResponsiveWindowProvider oldWidget) {
    return windowData != oldWidget.windowData;
  }

  // A widget can read both category and aspect. A change to either
  // should notify it. Interpolation depends on width and breakpoints,
  // so a widget that only interpolates can ignore height changes.
  @override
  bool updateShouldNotifyDependent(
    _ResponsiveWindowProvider oldWidget,
    Set<_WindowDependency> dependencies,
  ) {
    final previous = oldWidget.windowData;
    return (dependencies.contains(_WindowDependency.interpolation) &&
            (windowData.width != previous.width ||
                windowData.breakpoints != previous.breakpoints)) ||
        (dependencies.contains(_WindowDependency.category) &&
            windowData.category != previous.category) ||
        (dependencies.contains(_WindowDependency.aspect) &&
            windowData.aspect != previous.aspect);
  }
}

/// Provides responsive app window data to the widget subtree.
///
/// This widget is intended to wrap the root app widget, usually above
/// `MaterialApp`, `CupertinoApp`, or `WidgetsApp`.
///
/// It uses [LayoutBuilder], so it reads the layout constraints provided by its
/// parent. When placed at the root, this usually represents the current Flutter
/// app window size. Throws a [FlutterError] during layout if the available
/// width or height is unbounded.
///
/// Use [of] to depend on all responsive window data, or [categoryOf] and
/// [aspectOf] to depend only on the corresponding classification. These
/// selective dependencies avoid notifications for unrelated window changes.
/// Widgets may still rebuild for other reasons.
///
/// The default width breakpoints are defined by
/// [ResponsiveWindowBreakpoints.material3]:
///
/// - compact: widths under 600 logical pixels
/// - medium: widths from 600 to below 840 logical pixels
/// - expanded: widths from 840 to below 1200 logical pixels
/// - large: widths from 1200 to below 1600 logical pixels
/// - extraLarge: widths from 1600 logical pixels and above
///
/// See [Material Design 3 breakpoints](https://m3.material.io/foundations/layout/breakpoints/overview).
///
/// This widget does not control the native platform window. For desktop apps,
/// use a dedicated window management package when you need to configure the
/// physical window size, minimum size, title, or position.
class ResponsiveWindow extends StatelessWidget {
  /// Creates a responsive app window scope.
  const ResponsiveWindow({
    super.key,
    required this.child,
    this.breakpoints = ResponsiveWindowBreakpoints.material3,
  });

  /// The child widget that receives access to [ResponsiveWindowData].
  ///
  /// This is typically a `MaterialApp`, `CupertinoApp`, or `WidgetsApp`.
  final Widget child;

  /// The width breakpoints used to classify the available window width.
  final ResponsiveWindowBreakpoints breakpoints;

  /// Returns the data from the nearest [ResponsiveWindow], or null if absent.
  ///
  /// This method establishes a dependency on all responsive window data.
  static ResponsiveWindowData? maybeOf(BuildContext context) {
    return _ResponsiveWindowProvider.maybeOf(context)?.windowData;
  }

  /// Returns the data from the nearest [ResponsiveWindow].
  ///
  /// This method establishes a dependency on all responsive window data.
  ///
  /// Throws a [FlutterError] when no [ResponsiveWindow] exists above the given
  /// [context].
  static ResponsiveWindowData of(BuildContext context) {
    final ResponsiveWindowData? windowData = maybeOf(context);

    if (windowData == null) {
      throw _missingResponsiveWindowError();
    }

    return windowData;
  }

  /// Returns the width category of the nearest [ResponsiveWindow],
  /// or null if there is no such ancestor.
  ///
  /// This method establishes a dependency only on the responsive category.
  static ResponsiveWindowCategory? maybeCategoryOf(BuildContext context) {
    return _ResponsiveWindowProvider.maybeOf(
      context,
      dependency: _WindowDependency.category,
    )?.windowData.category;
  }

  /// Returns the width category of the nearest [ResponsiveWindow].
  ///
  /// This method establishes a dependency only on the responsive category.
  ///
  /// Throws a [FlutterError] when no [ResponsiveWindow] exists above the given
  /// [context].
  static ResponsiveWindowCategory categoryOf(BuildContext context) {
    final ResponsiveWindowCategory? category = maybeCategoryOf(context);

    if (category == null) {
      throw _missingResponsiveWindowError();
    }

    return category;
  }

  /// Returns the geometric aspect of the nearest [ResponsiveWindow],
  /// or null if there is no such ancestor.
  ///
  /// This method establishes a dependency only on the geometric aspect.
  static ResponsiveWindowAspect? maybeAspectOf(BuildContext context) {
    return _ResponsiveWindowProvider.maybeOf(
      context,
      dependency: _WindowDependency.aspect,
    )?.windowData.aspect;
  }

  /// Returns the geometric aspect of the nearest [ResponsiveWindow].
  ///
  /// This method establishes a dependency only on the geometric aspect.
  ///
  /// Throws a [FlutterError] when no [ResponsiveWindow] exists above the given
  /// [context].
  static ResponsiveWindowAspect aspectOf(BuildContext context) {
    final ResponsiveWindowAspect? aspect = maybeAspectOf(context);

    if (aspect == null) {
      throw _missingResponsiveWindowError();
    }

    return aspect;
  }

  // All required lookups report the same error when the scope is missing.
  static FlutterError _missingResponsiveWindowError() {
    return FlutterError(
      'No ResponsiveWindow found in context.\n'
      'Make sure ResponsiveWindow is placed above your app root, usually '
      'wrapping MaterialApp, CupertinoApp, or WidgetsApp.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth || !constraints.hasBoundedHeight) {
          throw FlutterError(
            'ResponsiveWindow requires bounded width and height constraints.\n'
            'Received $constraints.\n'
            'Place ResponsiveWindow above the scrollable or provide finite '
            'constraints on both axes.',
          );
        }

        return _ResponsiveWindowProvider(
          windowData: ResponsiveWindowData(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            breakpoints: breakpoints,
          ),
          child: child,
        );
      },
    );
  }
}

/// Resolves a value based on the current [ResponsiveWindowCategory].
///
/// The [compact] value is required and is used as the base fallback.
/// A null value in an optional category is treated as an omitted value.
///
/// For continuous numeric values, see [ResponsiveWindowNumericValue].
///
/// When the current category has no configured value, resolution falls back to
/// the nearest smaller configured category:
///
/// - compact uses [compact]
/// - medium uses [medium] or [compact]
/// - expanded uses [expanded], [medium], or [compact]
/// - large uses [large], [expanded], [medium], or [compact]
/// - extraLarge uses [extraLarge], [large], [expanded], [medium], or [compact]
@immutable
final class ResponsiveWindowValue<T> {
  /// Creates a responsive value resolver.
  const ResponsiveWindowValue({
    required this.compact,
    this.medium,
    this.expanded,
    this.large,
    this.extraLarge,
  });

  /// The value used for compact widths.
  final T compact;

  /// The value used for medium widths.
  final T? medium;

  /// The value used for expanded widths.
  final T? expanded;

  /// The value used for large widths.
  final T? large;

  /// The value used for extra-large widths.
  final T? extraLarge;

  /// Resolves the value using the current [ResponsiveWindowCategory] in [context].
  ///
  /// This method establishes a dependency only on the responsive category.
  ///
  /// Throws a [FlutterError] if there is no [ResponsiveWindow] ancestor.
  T resolve(BuildContext context) {
    return resolveFor(ResponsiveWindow.categoryOf(context));
  }

  /// Resolves the value for the category in [windowData].
  ///
  /// This method does not establish a dependency on the widget tree.
  T resolveWith(ResponsiveWindowData windowData) {
    return resolveFor(windowData.category);
  }

  /// Resolves the value for [category] without reading the widget tree.
  T resolveFor(ResponsiveWindowCategory category) {
    return _resolveEntry(category).value;
  }

  // Read only the explicitly configured value, before applying fallbacks.
  T? _valueFor(ResponsiveWindowCategory category) {
    return switch (category) {
      ResponsiveWindowCategory.compact => compact,
      ResponsiveWindowCategory.medium => medium,
      ResponsiveWindowCategory.expanded => expanded,
      ResponsiveWindowCategory.large => large,
      ResponsiveWindowCategory.extraLarge => extraLarge,
    };
  }

  // Search from the current category down to the closest configured value.
  // Keep track of which category supplied it so animated layouts can use
  // the same key while falling back to the same builder.
  _ResponsiveWindowValueEntry<T> _resolveEntry(
    ResponsiveWindowCategory category,
  ) {
    for (int i = category.index; i > 0; i--) {
      final candidate = ResponsiveWindowCategory.values[i];
      final T? value = _valueFor(candidate);

      if (value != null) {
        return _ResponsiveWindowValueEntry<T>(
          category: candidate,
          value: value,
        );
      }
    }

    // The required base value can itself be null when T is nullable.
    return _ResponsiveWindowValueEntry<T>(
      category: ResponsiveWindowCategory.compact,
      value: compact,
    );
  }
}

// Pairs a resolved value with the category that supplied it. For example,
// a medium window can use the compact entry if medium was omitted.
final class _ResponsiveWindowValueEntry<T> {
  const _ResponsiveWindowValueEntry({
    required this.category,
    required this.value,
  });

  // Animated layouts use this category as their key.
  final ResponsiveWindowCategory category;

  // The selected value, which may be null when T is nullable.
  final T value;
}

/// Calculates numeric values that change gradually with the window width.
///
/// Values are interpolated linearly between the starting widths of the
/// configured categories. The compact reference width is zero.
/// Omitted categories are skipped.
///
/// Equal values at consecutive reference points keep the interval constant.
/// Beyond the last configured point, the result stays at the last value.
extension ResponsiveWindowNumericValue<T extends num>
    on ResponsiveWindowValue<T> {
  /// Interpolates using the width and breakpoints of the nearest scope.
  ///
  /// This method depends on width and breakpoints. A change in height alone
  /// does not notify a widget through this dependency. Use
  /// [ResponsiveWindowValue.resolve] for discrete, category-only updates.
  ///
  /// Throws a [FlutterError] if there is no [ResponsiveWindow] ancestor.
  /// The same input requirements as [interpolateWith] apply.
  double interpolate(BuildContext context) {
    final provider = _ResponsiveWindowProvider.maybeOf(
      context,
      dependency: _WindowDependency.interpolation,
    );

    if (provider == null) {
      throw ResponsiveWindow._missingResponsiveWindowError();
    }

    return interpolateWith(provider.windowData);
  }

  /// Interpolates using [windowData] without reading the widget tree.
  ///
  /// With the default breakpoints and values of 12 for compact, 16 for
  /// medium, and 24 for expanded, a width of 720 yields 20.0.
  ///
  /// Returns a double even when all configured values are integers.
  /// Throws an [ArgumentError] if the width or any configured value is
  /// not finite.
  double interpolateWith(ResponsiveWindowData windowData) {
    final double width = windowData.width;

    if (!width.isFinite) {
      throw ArgumentError.value(width, 'width', 'Width must be finite.');
    }

    if (!compact.isFinite ||
        medium?.isFinite == false ||
        expanded?.isFinite == false ||
        large?.isFinite == false ||
        extraLarge?.isFinite == false) {
      throw ArgumentError('Interpolation values must be finite.');
    }

    double startWidth = 0.0;
    double startValue = compact.toDouble();

    if (width <= startWidth) return startValue;

    const categories = ResponsiveWindowCategory.values;

    for (int i = 1; i < categories.length; i++) {
      final category = categories[i];
      final T? value = _valueFor(category);

      // An omitted category adds no point to the interpolation interval.
      if (value == null) continue;

      final double endWidth = windowData.breakpoints._lowerBoundFor(category);
      final double endValue = value.toDouble();

      if (width == endWidth) return endValue;

      if (width < endWidth) {
        if (startValue == endValue) return startValue;

        // Use the fraction of the width interval covered so far to blend
        // the two values. At the midpoint, each contributes half.
        final double t = (width - startWidth) / (endWidth - startWidth);
        return startValue * (1.0 - t) + endValue * t;
      }

      startWidth = endWidth;
      startValue = endValue;
    }

    return startValue;
  }
}

/// Builds a widget using the current [ResponsiveWindowData].
///
/// When a smaller category supplies the builder, `windowData` still describes
/// the current window. For example, the compact builder can receive a medium
/// window's dimensions and category.
typedef ResponsiveWindowWidgetBuilder = Widget Function(
  BuildContext context,
  ResponsiveWindowData windowData,
);

/// Builds a responsive widget based on the current [ResponsiveWindowCategory].
///
/// The [compact] builder is required and is used as the base fallback.
///
/// Builders fall back from the current category to the nearest smaller
/// configured category, following the same behavior as [ResponsiveWindowValue].
///
/// The builder receives the complete window data and can rebuild when
/// dimensions or breakpoints change within the same category.
///
/// Flutter can preserve local state when it can reuse the same element.
/// Keep state that must survive layout changes above the replaced subtree.
class ResponsiveWindowBuilder extends StatelessWidget {
  /// The default transition duration used by [ResponsiveWindowBuilder.animated].
  static const Duration defaultTransitionDuration = Duration(milliseconds: 220);

  /// Creates a responsive widget builder without transitions.
  const ResponsiveWindowBuilder({
    super.key,
    required this.compact,
    this.medium,
    this.expanded,
    this.large,
    this.extraLarge,
  })  : _animated = false,
        _duration = null,
        _reverseDuration = null,
        _switchInCurve = Curves.linear,
        _switchOutCurve = Curves.linear,
        _transitionBuilder = null,
        _layoutBuilder = null;

  /// Creates a responsive widget builder with animated transitions.
  ///
  /// [AnimatedSwitcher] uses the category selected after applying fallback
  /// rules as the child key. A transition starts when that category changes.
  ///
  /// Resizing can rebuild the current layout without starting a transition.
  /// During a transition, outgoing and incoming layouts can coexist.
  /// A custom [layoutBuilder] can use [IgnorePointer] to prevent taps on
  /// outgoing layouts while keeping them visible.
  const ResponsiveWindowBuilder.animated({
    super.key,
    required this.compact,
    this.medium,
    this.expanded,
    this.large,
    this.extraLarge,
    Duration duration = ResponsiveWindowBuilder.defaultTransitionDuration,
    Duration? reverseDuration,
    Curve switchInCurve = Curves.easeOutCubic,
    Curve switchOutCurve = Curves.easeInCubic,
    AnimatedSwitcherTransitionBuilder transitionBuilder =
        AnimatedSwitcher.defaultTransitionBuilder,
    AnimatedSwitcherLayoutBuilder layoutBuilder =
        AnimatedSwitcher.defaultLayoutBuilder,
  })  : _animated = true,
        _duration = duration,
        _reverseDuration = reverseDuration,
        _switchInCurve = switchInCurve,
        _switchOutCurve = switchOutCurve,
        _transitionBuilder = transitionBuilder,
        _layoutBuilder = layoutBuilder;

  /// The builder used for compact widths.
  final ResponsiveWindowWidgetBuilder compact;

  /// The builder used for medium widths.
  final ResponsiveWindowWidgetBuilder? medium;

  /// The builder used for expanded widths.
  final ResponsiveWindowWidgetBuilder? expanded;

  /// The builder used for large widths.
  final ResponsiveWindowWidgetBuilder? large;

  /// The builder used for extra-large widths.
  final ResponsiveWindowWidgetBuilder? extraLarge;

  // Only the animated constructor wraps the selected layout in a switcher.
  final bool _animated;

  // The incoming duration is set for animated layouts. A null reverse
  // duration lets the outgoing layout use the same duration.
  final Duration? _duration;
  final Duration? _reverseDuration;

  // The incoming and outgoing layouts can use different easing curves.
  final Curve _switchInCurve;
  final Curve _switchOutCurve;

  // The animated constructor supplies both builders, using the switcher's
  // defaults unless the caller provides a custom transition or layout.
  final AnimatedSwitcherTransitionBuilder? _transitionBuilder;
  final AnimatedSwitcherLayoutBuilder? _layoutBuilder;

  @override
  Widget build(BuildContext context) {
    final ResponsiveWindowData windowData = context.windowData;

    final _ResponsiveWindowValueEntry<ResponsiveWindowWidgetBuilder> entry =
        ResponsiveWindowValue<ResponsiveWindowWidgetBuilder>(
      compact: compact,
      medium: medium,
      expanded: expanded,
      large: large,
      extraLarge: extraLarge,
    )._resolveEntry(windowData.category);

    // A fallback changes which callback runs. The data passed to it
    // still describes the current window.
    final Widget child = entry.value(context, windowData);

    if (!_animated) {
      return child;
    }

    return AnimatedSwitcher(
      duration: _duration!,
      reverseDuration: _reverseDuration,
      switchInCurve: _switchInCurve,
      switchOutCurve: _switchOutCurve,
      transitionBuilder: _transitionBuilder!,
      layoutBuilder: _layoutBuilder!,
      // Keep the same key when a resize still selects the same fallback.
      child: KeyedSubtree(
        key: ValueKey<ResponsiveWindowCategory>(entry.category),
        child: child,
      ),
    );
  }
}

/// Convenience extension for accessing responsive window information
/// from a [BuildContext].
extension BuildContextResponsiveWindow on BuildContext {
  /// Returns the data from the nearest [ResponsiveWindow].
  ///
  /// This getter establishes a dependency on all responsive window data.
  ///
  /// ```dart
  /// final Size size = context.windowData.size;
  /// ```
  ///
  /// Throws a [FlutterError] if there is no [ResponsiveWindow] ancestor.
  ResponsiveWindowData get windowData => ResponsiveWindow.of(this);

  /// Returns the data from the nearest [ResponsiveWindow], or null if absent.
  ///
  /// This getter establishes a dependency on all responsive window data.
  ResponsiveWindowData? get maybeWindowData => ResponsiveWindow.maybeOf(this);

  /// Returns the width category of the nearest [ResponsiveWindow].
  ///
  /// This getter establishes a dependency only on the responsive category.
  ///
  /// ```dart
  /// final bool showSidebar = context.windowCategory.isAtLeast(
  ///   ResponsiveWindowCategory.expanded,
  /// );
  /// ```
  ///
  /// Throws a [FlutterError] if there is no [ResponsiveWindow] ancestor.
  ResponsiveWindowCategory get windowCategory =>
      ResponsiveWindow.categoryOf(this);

  /// Returns the width category of the nearest [ResponsiveWindow],
  /// or null if there is no such ancestor.
  ///
  /// This getter establishes a dependency only on the responsive category.
  ResponsiveWindowCategory? get maybeWindowCategory =>
      ResponsiveWindow.maybeCategoryOf(this);

  /// Returns the geometric aspect of the nearest [ResponsiveWindow].
  ///
  /// This getter establishes a dependency only on the geometric aspect.
  ///
  /// Throws a [FlutterError] if there is no [ResponsiveWindow] ancestor.
  ResponsiveWindowAspect get windowAspect => ResponsiveWindow.aspectOf(this);

  /// Returns the geometric aspect of the nearest [ResponsiveWindow],
  /// or null if there is no such ancestor.
  ///
  /// This getter establishes a dependency only on the geometric aspect.
  ResponsiveWindowAspect? get maybeWindowAspect =>
      ResponsiveWindow.maybeAspectOf(this);
}
