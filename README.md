[![Pub Version](https://img.shields.io/pub/v/responsive_window.svg)](https://pub.dev/packages/responsive_window)
[![Pub Points](https://img.shields.io/pub/points/responsive_window)](https://pub.dev/packages/responsive_window/score)
[![License](https://img.shields.io/github/license/gabriel-x-duarte/responsive_window.svg)](https://github.com/gabriel-x-duarte/responsive_window/blob/main/LICENSE)
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-blue)](https://pub.dev/packages/responsive_window)

An app-level utility for reading the current Flutter app window size
from anywhere in the widget tree.

Use it to make simple and predictable layout decisions based on window size or
width breakpoints, without scaling widgets or detecting physical device types.

You can also interpolate numeric values, such as padding or spacing, to
adjust them gradually as the available width changes.

Upgrading from 2.x? See [Migrating from 2.x to 3.0.0](#migrating-from-2x-to-300).

[Getting started](#getting-started) · [Usage](#usage) ·
[Values](#resolve-responsive-values) · [Interpolation](#interpolate-responsive-values) ·
[Builders](#build-responsive-widgets) · [Custom breakpoints](#custom-breakpoints) ·
[Selective updates](#selective-responsive-dependencies) ·
[Advanced usage](#advanced-usage) · [Local scopes](#advanced-scope-usage) ·
[FAQ](#faq)

## Features

- App-level responsive window scope for Flutter apps
- Material Design 3-inspired width breakpoints
- Supports `compact`, `medium`, `expanded`, `large`, and `extraLarge`
- Access responsive window data from `BuildContext`
- Provides window `width`, `height`, Flutter `Size`, `category`, and boolean helpers
- Provides breakpoint configuration through `ResponsiveWindowBreakpoints`
- Provides geometric aspect helpers with `landscape`, `portrait`, and `square`
- Supports selective dependencies on responsive category and aspect
- Provides optional accessors when a responsive window scope may not exist
- Compares responsive categories with `isAtLeast`, `isAtMost`, and `isBetween`
- Resolves responsive values with breakpoint fallbacks
- Interpolates numeric values linearly between configured width categories
- Builds responsive widgets with optional animated transitions
- Supports nested responsive window scopes for advanced layouts
- Uses Flutter widgets only, with no dependency on Material widgets
- Does not configure native desktop windows

## Default Breakpoints

`ResponsiveWindow` uses Material Design 3-inspired width breakpoints by default.

The responsive category is based on the available window width. It does not
detect the physical device type.

A desktop window resized to a narrow width can be classified as `compact`.

A wide tablet or desktop window can be classified as `expanded`, `large`, or
`extraLarge`.

| Category | Width |
|---|---:|
| `compact` | `< 600` |
| `medium` | `>= 600 && < 840` |
| `expanded` | `>= 840 && < 1200` |
| `large` | `>= 1200 && < 1600` |
| `extraLarge` | `>= 1600` |

All widths are measured in Flutter logical pixels.

At exactly `600` logical pixels, the window enters `medium`. At `840`, it
enters `expanded`. Each breakpoint marks the end of one range and the
start of the next.

The default values are also available as
`ResponsiveWindowBreakpoints.material3` when you want to pass them explicitly.

Reference: [Material Design 3 breakpoints](https://m3.material.io/foundations/layout/breakpoints/overview).

## Getting Started

Add the package to your Flutter app from the project directory.

```sh
flutter pub add responsive_window
```

#### Wrap your app

Place `ResponsiveWindow` above your root app widget, usually `MaterialApp`,
`CupertinoApp`, or `WidgetsApp`. This gives the widgets below it access to
the available width and height. We call this part of the tree a responsive
window scope.

Try this complete example in `lib/main.dart`. It shows the current width,
height, and width category. Resize the window or rotate the device to see
which values change.

```dart
import 'package:flutter/material.dart';
import 'package:responsive_window/responsive_window.dart';

void main() {
  runApp(
    const ResponsiveWindow(
      child: MaterialApp(
        home: HomePage(),
      ),
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ResponsiveWindowData windowData = context.windowData;

    return Scaffold(
      body: Center(
        child: Text(
          'Width: ${windowData.width}\n'
          'Height: ${windowData.height}\n'
          'Category: ${windowData.category.name}',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
```

Try changing the width from `590` to `610` logical pixels. The label
changes from `compact` to `medium`. Increase it to `720` and the width
changes again, but the category stays `medium`.

## Usage

#### Read window data

In the example above, `HomePage` is below `ResponsiveWindow`. Its
`BuildContext` can therefore read the data for that scope.

```dart
final ResponsiveWindowData windowData = context.windowData;

final double width = windowData.width;
final double height = windowData.height;
final Size size = windowData.size;
```

`windowData.size` returns the dimensions of the nearest responsive window
scope as a Flutter `Size`. At the app level, this usually represents the
current app window size.

Reading `context.windowData` establishes a dependency on the complete
`ResponsiveWindowData`.

This means the widget is notified when the responsive window data changes,
including width, height, or configured breakpoints.

For example, a widget displaying the width should update from `900` to
`950`. A widget that only chooses a layout based on the category can
keep using the same layout. Flutter lets us track those needs separately.

The following examples are snippets for use inside a widget's `build`
method unless they include the method itself. They use the same imports
as the app above. Each snippet illustrates a separate choice unless
the instructions say to combine them.

#### Use the responsive category

Use `context.windowCategory` when the width category is enough to choose
a layout. If you already have `windowData`, its `category` property gives
you the same `ResponsiveWindowCategory`.

Suppose you're building a product catalog. You want a single column on
narrow windows, two columns on medium and expanded windows, and four
columns on larger ones. You can express that choice with a `switch`.

```dart
final ResponsiveWindowCategory category = context.windowCategory;

final int columns = switch (category) {
  ResponsiveWindowCategory.compact => 1,
  ResponsiveWindowCategory.medium => 2,
  ResponsiveWindowCategory.expanded => 2,
  ResponsiveWindowCategory.large => 4,
  ResponsiveWindowCategory.extraLarge => 4,
};
```

At a width of `900` logical pixels, the category is `expanded`, so the
catalog has two columns. We'll use that number in a
[product grid](#resolve-responsive-values).

Resizing the window from `900` to `950` logical pixels keeps it in the
`expanded` category with the default breakpoints.

Widgets depending only on `context.windowCategory` are not notified by the
nearest `ResponsiveWindow` for that change.

#### Compare responsive categories

Sometimes several categories share the same layout decision. For example,
a sidebar might be useful on `expanded`, `large`, and `extraLarge` windows.

If you already have the full window data, you could check each category.

```dart
final bool showSidebar =
    windowData.isExpanded || windowData.isLarge || windowData.isExtraLarge;
```

You can express the same rule with `isAtLeast`. When you only need the
category, read it directly from the context.

```dart
final ResponsiveWindowCategory category = context.windowCategory;

final bool showSidebar = category.isAtLeast(
  ResponsiveWindowCategory.expanded,
);
```

Use `isAtMost` for a range starting at `compact`. For example, you might
want smaller toolbar controls on `compact` and `medium` windows.

```dart
final bool useCompactControls = context.windowCategory.isAtMost(
  ResponsiveWindowCategory.medium,
);
```

Use `isBetween` when the range has both a lower and an upper limit.
For example, show two panes on `medium`, `expanded`, and `large` windows.

```dart
final bool showTwoPanes = context.windowCategory.isBetween(
  ResponsiveWindowCategory.medium,
  ResponsiveWindowCategory.large,
);
```

All three methods include their endpoints. If the two limits of
`isBetween` are equal, only that category matches. If the minimum is
larger than the maximum, `isBetween` returns `false`.

You can also call these methods on `ResponsiveWindowData`. For example,
`windowData.isAtLeast(ResponsiveWindowCategory.expanded)` uses the category
of the data you already have. Custom breakpoints keep the same category order.

#### Use the window aspect

Two windows with the same width can have different shapes. For example,
a `900 × 500` window is wider than it is tall, while a `900 × 1000` window
is taller than it is wide. Both are `expanded`.

Use `context.windowAspect` to read the shape of the available area as a
`ResponsiveWindowAspect`. If you already have `windowData`, use its `aspect`
property or the `isLandscape`, `isPortrait`, and `isSquare` helpers.

The aspect is calculated from the current responsive window scope:

- `landscape`: `width > height`
- `portrait`: `height > width`
- `square`: `width == height`

It does not identify the physical device orientation.

For example, you can place two items side by side in a landscape window
and stack them vertically in portrait and square windows.

```dart
Widget build(BuildContext context) {
  final ResponsiveWindowAspect aspect = context.windowAspect;

  return Scaffold(
    body: Center(
      child: Flex(
        mainAxisSize: MainAxisSize.min,
        direction: aspect == ResponsiveWindowAspect.landscape
            ? Axis.horizontal
            : Axis.vertical,
        children: const [
          Text('Item 1'),
          SizedBox.square(dimension: 12),
          Text('Item 2'),
        ],
      ),
    ),
  );
}
```

`context.windowAspect` establishes a dependency only on the geometric aspect.

For example, changing a window from `900 × 500` to `900 × 700` logical pixels
does not change its `landscape` aspect.

Widgets depending only on `context.windowAspect` are not notified by the
nearest `ResponsiveWindow` for that change.

#### Resolve responsive values

Use `ResponsiveWindowValue` to choose a value based on the current responsive
category.

This is useful when layout values should react to the current window size, such
as padding, spacing, column count, or maximum content width.

Let's build the product grid from the category example. The column count
changes at `600` and `1200` logical pixels. Instead of listing all five
categories in a `switch`, you can specify the starting count and the
categories where it changes. You can choose the padding independently.

To try this in the first example, replace `HomePage.build` with the method
below.

```dart
Widget build(BuildContext context) {
  final double padding = const ResponsiveWindowValue<double>(
    compact: 16,
    expanded: 24,
    large: 32,
  ).resolve(context);

  final int columns = const ResponsiveWindowValue<int>(
    compact: 1,
    medium: 2,
    large: 4,
  ).resolve(context);

  return Scaffold(
    body: GridView.count(
      crossAxisCount: columns,
      padding: EdgeInsets.all(padding),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: List.generate(
        12,
        (index) => Card(
          child: Center(child: Text('Product ${index + 1}')),
        ),
      ),
    ),
  );
}
```

At `900` logical pixels, the window is `expanded`. The padding is `24`,
but which column count should the grid use? There is no `expanded` entry
for `columns`, so it uses the nearest smaller category with a value.
That category is `medium`, which gives the grid two columns.

This is how **fallback** works. The two settings are resolved independently.

| Category | Columns | Padding |
|---|---:|---:|
| `compact` | 1 | 16 |
| `medium` | 2 | 16 |
| `expanded` | 2 | 24 |
| `large` | 4 | 32 |
| `extraLarge` | 4 | 32 |

`compact` is required and works as the base fallback.

Values fall back from the current category to the nearest smaller configured
category:

- `compact` uses `compact`
- `medium` uses `medium` or `compact`
- `expanded` uses `expanded`, `medium`, or `compact`
- `large` uses `large`, `expanded`, `medium`, or `compact`
- `extraLarge` uses `extraLarge`, `large`, `expanded`, `medium`, or `compact`

**Choosing a resolution method**

Use `resolve(context)` to read the current category from the nearest
`ResponsiveWindow`. If the width changes within the same category, this
call alone does not cause the scope to notify the widget.

The same rule can be used with data you already have. First, give the
column configuration a name.

```dart
const columnCount = ResponsiveWindowValue<int>(
  compact: 1,
  medium: 2,
  large: 4,
);
```

Choose the call that matches what you have available.

| What you have | How to get the column count |
|---|---|
| A widget's `BuildContext` | `columnCount.resolve(context)` |
| A `ResponsiveWindowData` instance | `columnCount.resolveWith(windowData)` |
| A `ResponsiveWindowCategory` | `columnCount.resolveFor(category)` |

The last two methods use only the argument you pass. For example,
`columnCount.resolveFor(ResponsiveWindowCategory.expanded)` returns `2`
even outside a widget tree.

If you only have a context and need the column count, use `resolve(context)`.
Calling `resolveWith(context.windowData)` would first read all window data
and make the widget depend on width, height, and breakpoints.

**Optional values**

Optional values that are `null` are treated as not configured, so resolution
continues to the nearest smaller configured category.

Values such as `0`, `false`, and an empty string are explicit values. For
example, setting `medium: 0` overrides the `compact` value for medium widths.

If `T` is nullable, the required `compact` value can itself be `null`.

```dart
const label = ResponsiveWindowValue<String?>(
  compact: null,
  expanded: 'Details',
);
```

In this example, both `compact` and `medium` resolve to `null`. Starting at
`expanded`, the label is `'Details'`.

**Choosing a widget**

For a small change, such as adding more detail to a button label when
space allows, you can use `ResponsiveWindowValue<Widget>`.

```dart
final Widget label = const ResponsiveWindowValue<Widget>(
  compact: Text('Add'),
  expanded: Text('Add to cart'),
).resolve(context);
```

For larger layout changes, see [Build responsive widgets](#build-responsive-widgets).

#### Interpolate responsive values

The product grid changes its column count in steps. Between widths `600`
and `840`, for instance, it keeps two columns. What if you want the space
around those columns to grow gradually?

Go back to the [product grid](#resolve-responsive-values). Keep the
column calculation and the `GridView.count`. Replace just the `padding`
declaration with the following code.

```dart
final double padding = const ResponsiveWindowValue<double>(
  compact: 12,
  medium: 16,
  expanded: 24,
).interpolate(context);
```

Try resizing from `660` to `780` logical pixels. The padding grows from
`18` to `22` while the grid keeps two columns.

You can use the same approach for spacing, corner radii, icon sizes, font
sizes, or other dimensions that should change gradually.

**How reference widths work**

Each configured value is associated with the width at which its category
begins. The first reference width, for `compact`, is always `0`.

With the default breakpoints, `medium` begins at `600` logical pixels and
`expanded` begins at `840`. The example above therefore defines three
reference points.

| Category | Reference width | Configured value |
|---|---:|---:|
| `compact` | 0 | 12 |
| `medium` | 600 | 16 |
| `expanded` | 840 | 24 |

The `compact` field in `ResponsiveWindowBreakpoints` sets the upper boundary
of the compact range. The `compact` field in `ResponsiveWindowValue` sets
the value at the beginning of that range.

For example, with the default breakpoints, the padding starts at `12` at
width `0` and reaches `16` at width `600`. From there, it increases to `24`
at width `840`.

**Choosing between resolution and interpolation**

You can use both methods on the same `ResponsiveWindowValue` instance.

```dart
const spacing = ResponsiveWindowValue<double>(
  compact: 12,
  medium: 16,
  expanded: 24,
);

final double fixedPadding = spacing.resolve(context);
final double fluidPadding = spacing.interpolate(context);
```

`resolve(context)` selects a value for the current category using the
fallback rules described above. `interpolate(context)` uses the position
of the current width between two configured reference points.

| Width (logical pixels) | Category | `spacing.resolve(context)` | `spacing.interpolate(context)` |
|---:|---|---:|---:|
| 0 | `compact` | 12 | 12 |
| 360 | `compact` | 12 | 14.4 |
| 400 | `compact` | 12 | ≈ 14.67 |
| 600 | `medium` | 16 | 16 |
| 700 | `medium` | 16 | ≈ 19.33 |
| 720 | `medium` | 16 | 20 |
| 780 | `medium` | 16 | 22 |
| 840 | `expanded` | 24 | 24 |
| 1089 | `expanded` | 24 | 24 |
| 1920 | `extraLarge` | 24 | 24 |

At width `720`, the window is halfway between `600` and `840`. The padding
is therefore halfway between `16` and `24`.

At width `1089`, the padding is still `24`. Since `expanded` is the last
category with a configured value, there is no further change in padding
as the window grows.

Interpolation calculates a value for the current width. If the width jumps
from `600` to `840` in a single frame, the padding in this example
changes from `16` to `24` in that frame. Interpolation does not start a
timed animation.

If you want to switch between entire layouts, you can continue with
[Build responsive widgets](#build-responsive-widgets). The rest of this
section explains the calculation and how to control the intervals.

**How the intermediate value is calculated**

Consider a window that is `700` logical pixels wide.

1. Find the configured points on either side of the current width.
   Here, the padding is `16` at width `600` and `24` at width `840`.
2. Calculate the width of the entire interval. It spans `840 - 600 = 240`
   logical pixels.
3. Calculate how far the current width is from the start of the interval.
   The window is `700 - 600 = 100` logical pixels into the interval.
4. Divide that distance by the width of the interval. The fraction is
   `100 / 240`, or approximately `41.67%`.
5. Apply the same fraction to the change in padding. The difference is
   `24 - 16 = 8`. Add that fraction of `8` to the starting value of `16`.

```text
16 + (24 - 16) × (100 / 240) ≈ 19.33
```

The same calculation works when a value decreases. For example, with
`medium: 24` and `expanded: 16`, the padding decreases from `24` to `16`
between widths `600` and `840`.

Only the breakpoint widths must be strictly increasing. The values you
interpolate can increase, decrease, or stay the same from one interval
to the next.

**What happens when a category is omitted**

Suppose you configure only `compact` and `expanded`.

```dart
const spacing = ResponsiveWindowValue<double>(
  compact: 12,
  expanded: 24,
);
```

When resolving a value for `medium`, `resolve` falls back to `compact`
and returns `12`.

When interpolating, omitted categories are skipped. The two configured
points are `12` at width `0` and `24` at width `840`. At width `420`, the
interpolated value is already `18`, even though the window is still
classified as `compact`.

**Keeping a value constant until a specific breakpoint**

If you want the padding to stay at `12` until the window reaches `600`
logical pixels, explicitly set `medium` to the same value as `compact`.

```dart
const spacing = ResponsiveWindowValue<double>(
  compact: 12,
  medium: 12,
  expanded: 24,
);
```

Now the first two points have the same value. The padding stays at `12`
from width `0` through `600` and then increases to `24` at width `840`.

Compare the interpolated values for the two configurations.

| Width (logical pixels) | `medium` omitted | `medium: 12` |
|---:|---:|---:|
| 0 | 12 | 12 |
| 420 | 18 | 12 |
| 600 | ≈ 20.57 | 12 |
| 720 | ≈ 22.29 | 18 |
| 840 | 24 | 24 |

**Supported numeric types**

The `ResponsiveWindowNumericValue<T extends num>` extension provides
`interpolate` and `interpolateWith` for numeric types such as `int`,
`double`, and `num`.

Both methods return a `double`. Even when all configured values are
integers, an intermediate value can have a fractional part.

```dart
final double padding = const ResponsiveWindowValue<int>(
  compact: 12,
  medium: 16,
  expanded: 24,
).interpolate(context);
```

For example, at width `700`, this still returns approximately `19.33`.

Interpolation is unavailable for types such as `Widget`, `String`, or
`bool`. Use `resolve`, `resolveWith`, or `resolveFor` for those values.

**Interpolating with existing window data**

If you already have a `ResponsiveWindowData` instance, pass it directly
to `interpolateWith`.

```dart
double paddingFor(ResponsiveWindowData windowData) {
  return const ResponsiveWindowValue<double>(
    compact: 12,
    medium: 16,
    expanded: 24,
  ).interpolateWith(windowData);
}
```

This method uses the width and breakpoints of the supplied instance. You
can call it without a `BuildContext` or a `ResponsiveWindow` ancestor.

A category alone is insufficient for interpolation. For example, widths
`700` and `780` both belong to `medium`, but the padding at those widths
is approximately `19.33` and `22`, respectively.

`interpolate(context)` observes width and breakpoints. A change in height
alone cannot change the result. See [Responsive dependencies](#selective-responsive-dependencies)
for details about updates.

**Limits and invalid inputs**

- With only `compact` configured, the result stays constant at every finite width.
- A finite width of zero or less returns the `compact` value.
- A width at or above the last configured point returns the last configured value.
- A non-finite width or configured numeric value (`NaN` or infinity) causes
  an `ArgumentError`, even if the invalid value is outside the current interval.

#### Build responsive widgets

Use `ResponsiveWindowBuilder` when the widget tree should change based on the
current responsive category.

In a product catalog, you might use a list on narrow windows and a grid
on wider ones. Each callback builds the layout for its range. The following
widget can be used as the `body` of a `Scaffold`.

```dart
ResponsiveWindowBuilder(
  compact: (context, windowData) {
    return ListView.builder(
      itemCount: 12,
      itemBuilder: (context, index) => ListTile(
        title: Text('Product ${index + 1}'),
      ),
    );
  },
  expanded: (context, windowData) {
    return GridView.count(
      crossAxisCount: 3,
      children: List.generate(
        12,
        (index) => Card(
          child: Center(child: Text('Product ${index + 1}')),
        ),
      ),
    );
  },
)
```

`compact` is required and works as the base fallback.

Builders follow the same fallback rule as `ResponsiveWindowValue`. If the
current category does not define a builder, `ResponsiveWindowBuilder` uses the
nearest smaller configured builder.

In the example above, `medium` uses the `compact` builder, while `large` and
`extraLarge` use the `expanded` builder.

Each builder receives:

- The current `BuildContext`
- The current `ResponsiveWindowData`

This allows a builder to access the current width, height, category, aspect,
and configured breakpoints.

The data passed to the callback always describes the current scope. For
example, when a `medium` window uses the `compact` builder, the callback
still receives `windowData.category == ResponsiveWindowCategory.medium`.

Unlike `ResponsiveWindowValue.resolve(context)`, `ResponsiveWindowBuilder`
depends on the complete window data.

Consequently, a change in width or height can rebuild the selected layout
even when the responsive category remains unchanged.

This is useful when a layout needs to react to dimension changes within the
same breakpoint category.

Use `ResponsiveWindowBuilder` instead of `ResponsiveWindowValue<Widget>` when
the responsive change affects a larger widget tree, needs access to
`ResponsiveWindowData` inside the builder, or is easier to read as separate
layout branches.

At `720` logical pixels, for instance, the window is `medium` and the
`compact` callback builds the list. At `840`, the `expanded` callback
builds the grid. See [Using values inside a builder](#using-values-inside-a-builder)
for an example that also adjusts spacing within a category.

**Choosing a layout using only the category**

If your layout needs only the category, you can select a `WidgetBuilder`
with `ResponsiveWindowValue`. Only the selected callback runs.

```dart
Widget build(BuildContext context) {
  final WidgetBuilder buildLayout = ResponsiveWindowValue<WidgetBuilder>(
    compact: (context) => const Center(child: Text('List layout')),
    expanded: (context) => const Center(child: Text('Grid layout')),
  ).resolve(context);

  return buildLayout(context);
}
```

Resizing from `900` to `950` keeps the category at `expanded`, so this
selection alone does not notify the widget. Going from `590` to `610`
changes the category and triggers an update even though both widths
select the list layout. Reading `context.windowData` inside the callback
would also subscribe this widget to the complete data.

#### Build responsive widgets with animation

Use `ResponsiveWindowBuilder.animated` when switching between responsive layouts
should be animated.

The default transition duration is 220 milliseconds.

Here we use a text label for each layout so you can see which builder
is active as the window changes size.

```dart
ResponsiveWindowBuilder.animated(
  compact: (context, windowData) {
    return const Center(child: Text('Compact layout'));
  },
  medium: (context, windowData) {
    return const Center(child: Text('Medium layout'));
  },
  large: (context, windowData) {
    return const Center(child: Text('Large layout'));
  },
)
```

Animated transitions run when the category that supplies the builder changes
after applying fallback rules. We call this the **resolved category**.

For example, if `expanded` falls back to `medium`, resizing between `medium` and
`expanded` does not trigger a layout transition because the resolved category
remains `medium`.

Changes to window dimensions can still rebuild the current layout without
starting a new transition.

For details about keys, state, and outgoing widgets, see
[Animated transitions](#animated-transitions).

## Custom Breakpoints

To change the boundaries between categories, pass `breakpoints` when wrapping
your app. This example uses the `HomePage` from [Getting Started](#getting-started).

```dart
const ResponsiveWindow(
  breakpoints: ResponsiveWindowBreakpoints(
    compact: 640,
    medium: 900,
    expanded: 1280,
    large: 1680,
  ),
  child: MaterialApp(home: HomePage()),
)
```

Breakpoints must be finite values greater than 0 and strictly increasing.
Two adjacent breakpoints cannot have the same value.

The `const` constructor checks these rules with assertions. For fixed
breakpoints like those above, you can keep using that constructor.

**Loading breakpoints at runtime**

Suppose your app downloads a layout configuration. The server could send
the same width for `compact` and `medium` by mistake. That would leave no
widths in the `medium` range.

Use `ResponsiveWindowBreakpoints.validated` to check runtime values in
every build mode, including release. This factory is available from 3.1.0.

```dart
ResponsiveWindowBreakpoints loadBreakpoints({
  required double compact,
  required double medium,
  required double expanded,
  required double large,
}) {
  try {
    return ResponsiveWindowBreakpoints.validated(
      compact: compact,
      medium: medium,
      expanded: expanded,
      large: large,
    );
  } on ArgumentError {
    // This app uses the defaults when the downloaded bounds are invalid.
    return ResponsiveWindowBreakpoints.material3;
  }
}
```

The factory throws an `ArgumentError` identifying the first invalid bound
in category order. For example, if `compact` and `medium` are both `640`,
the error identifies `medium`. The example chooses to use the defaults.
Your app could also keep its last valid configuration.

Validate the values when you load them and pass the resulting object to
`ResponsiveWindow`. You can reuse it for subsequent builds.

**How the boundaries apply**

The values represent upper width boundaries. For example, with `compact: 640`,
widths smaller than `640` are classified as `compact`.

The remaining categories use the next configured boundaries.

`ResponsiveWindowBreakpoints` supports value equality, so two instances with
the same configured boundaries are considered equal.

Updating the breakpoints can change the current category even if the available
window width remains the same.

When breakpoints change without changing the responsive category, category-only
dependents are not notified by the responsive window provider.

Consumers depending on complete window data are notified when the configured
breakpoints actually differ.

**How custom breakpoints affect interpolation**

The upper boundary of each category is also the lower boundary of the next
one. The example above moves the start of `medium` from `600` to `640` and
the start of `expanded` from `840` to `900`.

| Category | Default reference width | Custom reference width |
|---|---:|---:|
| `compact` | 0 | 0 |
| `medium` | 600 | 640 |
| `expanded` | 840 | 900 |
| `large` | 1200 | 1280 |
| `extraLarge` | 1600 | 1680 |

Consider the same padding values used in the interpolation example.

```dart
const spacing = ResponsiveWindowValue<double>(
  compact: 12,
  medium: 16,
  expanded: 24,
);
```

At width `700`, the window is classified as `medium` with either set of
breakpoints. However, its position between the two reference widths changes.

| Result at width `700` | Default breakpoints | Custom breakpoints |
|---|---:|---:|
| `context.windowCategory` | `medium` | `medium` |
| `spacing.resolve(context)` | 16 | 16 |
| `spacing.interpolate(context)` | ≈ 19.33 | ≈ 17.85 |

With the custom breakpoints, the width is `60` logical pixels into an
interval of `260`. The result is `16 + (24 - 16) × (60 / 260) ≈ 17.85`.

This is why a change in breakpoints can affect the interpolated padding
even when the width and category stay the same.

## Selective Responsive Dependencies

`ResponsiveWindow` uses Flutter's `InheritedModel` internally to support
selective dependencies.

This allows widgets to depend only on the responsive information they actually
need, instead of depending on the entire window data object.

The provider inside `ResponsiveWindow` shares the window data with
descendant widgets. It tracks which information each widget reads and
uses that information to decide when to notify it.

| Accessor | Dependency | Notified by the provider when |
|---|---|---|
| `context.windowData` | Complete window data | Window data changes |
| `context.windowCategory` | Responsive category | Category changes |
| `context.windowAspect` | Geometric aspect | Aspect changes |

The same distinction applies when resolving values or building responsive
layouts. The following table shows which dependency each operation adds.

| Operation | Dependency on the nearest responsive scope |
|---|---|
| `resolve(context)` | Responsive category |
| `resolveWith(windowData)` | None added by the method |
| `resolveFor(category)` | None added by the method |
| `interpolate(context)` | Width and breakpoints |
| `interpolateWith(windowData)` | None added by the method |
| `ResponsiveWindowBuilder` | Complete window data |
| `ResponsiveWindowBuilder.animated` | Complete window data |

For example, `columnCount.resolveFor(context.windowCategory)` reads the category
through the getter. The getter establishes the selective dependency.
Passing a category you already have to `resolveFor` requires no additional
lookup.

#### Combine responsive dependencies

Suppose a product page should show a side panel only when the window is
at least `expanded` and wider than it is tall.

```dart
final ResponsiveWindowCategory category = context.windowCategory;
final ResponsiveWindowAspect aspect = context.windowAspect;

final bool showSidePanel =
    category.isAtLeast(ResponsiveWindowCategory.expanded) &&
    aspect == ResponsiveWindowAspect.landscape;
```

In this case, the widget is notified when either the responsive category
or the geometric aspect changes.

If the same widget also accesses `context.windowData`, it establishes a
dependency on the complete window data.

Flutter accumulates these dependencies for each element. If an element
reads `context.windowData` and later reads only `context.windowCategory`,
the earlier complete dependency can remain active while the element stays
attached to the same provider. To isolate a selective read, perform it in
a separate child widget using that child's own context.

**Important:** Selective dependencies control notifications from the
`ResponsiveWindow` provider. They do not prevent widgets from rebuilding
for other reasons, such as parent rebuilds, local `setState` calls, or changes
to other inherited dependencies.

#### Updates during interpolation

`interpolate(context)` observes the width and breakpoints of the nearest
`ResponsiveWindow`. A widget using it can be notified as the width changes
within the same category. Changing the breakpoints can also change the
result at a fixed width.

For example, consider the spacing configuration with `compact: 12`,
`medium: 16`, and `expanded: 24`. Resizing from `720 × 500` to `720 × 1000`
changes the window aspect. A widget that only calls
`interpolate(context)` keeps its padding of `20` and receives no
notification for this change. If the same widget also reads
`context.windowAspect`, that dependency triggers a notification.

The scope compares the width and the breakpoint configuration. A change
to either can notify the widget even when the result stays constant, for
example beyond the last configured point.

`interpolateWith(windowData)` does not establish an inherited dependency.
Any dependency comes from how you obtained `windowData`.

#### Access responsive data without a guaranteed scope

When a `ResponsiveWindow` ancestor may not exist, use an optional accessor.

```dart
Widget build(BuildContext context) {
  final ResponsiveWindowData? windowData = context.maybeWindowData;

  if (windowData == null) {
    return const Text('Window size unavailable');
  }

  return Text('Window width: ${windowData.width}');
}
```

You can also read the category or aspect optionally:

```dart
final ResponsiveWindowCategory? category = context.maybeWindowCategory;

final ResponsiveWindowAspect? aspect = context.maybeWindowAspect;
```

All optional accessors return `null` when no `ResponsiveWindow` ancestor exists.

Required accessors throw a `FlutterError` when the scope is missing:

```dart
final ResponsiveWindowData windowData = context.windowData;

final ResponsiveWindowCategory category = context.windowCategory;

final ResponsiveWindowAspect aspect = context.windowAspect;
```

The same functionality is available through the static API:

| BuildContext accessor | Static API |
|---|---|
| `context.windowData` | `ResponsiveWindow.of(context)` |
| `context.maybeWindowData` | `ResponsiveWindow.maybeOf(context)` |
| `context.windowCategory` | `ResponsiveWindow.categoryOf(context)` |
| `context.maybeWindowCategory` | `ResponsiveWindow.maybeCategoryOf(context)` |
| `context.windowAspect` | `ResponsiveWindow.aspectOf(context)` |
| `context.maybeWindowAspect` | `ResponsiveWindow.maybeAspectOf(context)` |

The static and extension APIs establish the same corresponding dependencies.

Both APIs always use the nearest `ResponsiveWindow` ancestor.

`resolve(context)` and `interpolate(context)` also require a responsive
scope. If the scope is optional, you can check the corresponding nullable
accessor first and pass the result to `resolveFor` or `interpolateWith`
when it is available.

#### Window data reference

The following properties and helpers are available on the object returned
by `context.windowData`.

- `windowData.width`
- `windowData.height`
- `windowData.size`
- `windowData.breakpoints`
- `windowData.category`
- `windowData.aspect`
- `windowData.compactBreakpoint`
- `windowData.mediumBreakpoint`
- `windowData.expandedBreakpoint`
- `windowData.largeBreakpoint`
- `windowData.isCompact`
- `windowData.isMedium`
- `windowData.isExpanded`
- `windowData.isLarge`
- `windowData.isExtraLarge`
- `windowData.isLandscape`
- `windowData.isPortrait`
- `windowData.isSquare`
- `windowData.isAtLeast(category)`
- `windowData.isAtMost(category)`
- `windowData.isBetween(minimumCategory, maximumCategory)`

## Advanced Usage

#### Using values inside a builder

Suppose you want to use the same grid layout for `compact` and `medium`
widths, but change the number of columns at `600` logical pixels and
increase the padding gradually.

You can pass the data received by the builder directly to `resolveWith`
and `interpolateWith`.

```dart
Widget build(BuildContext context) {
  const columns = ResponsiveWindowValue<int>(
    compact: 1,
    medium: 2,
  );

  const padding = ResponsiveWindowValue<double>(
    compact: 12,
    medium: 16,
    expanded: 24,
  );

  return ResponsiveWindowBuilder(
    compact: (context, windowData) {
      return GridView.count(
        crossAxisCount: columns.resolveWith(windowData),
        padding: EdgeInsets.all(padding.interpolateWith(windowData)),
        children: List.generate(
          12,
          (index) => Card(
            child: Center(child: Text('Product ${index + 1}')),
          ),
        ),
      );
    },
    expanded: (context, windowData) {
      return const Center(child: Text('Expanded catalog'));
    },
  );
}
```

At width `660`, the `compact` builder receives the data for a `medium`
window. The grid has two columns and `18` logical pixels of padding.

At width `780`, the same builder still produces two columns, but the padding
has increased to `22`. At `840`, the `expanded` builder takes over.

#### Animated transitions

Recall the animated example with builders for `compact`, `medium`, and
`large`. Both `medium` and `expanded` windows display the medium layout.

`ResponsiveWindowBuilder.animated` uses Flutter's `AnimatedSwitcher` internally.

The resolved category determines the key of the child passed to
`AnimatedSwitcher`.

Consider two consecutive changes in width with these three builders.

- From `medium` to `expanded`, both widths use the `medium` builder.
  The key stays the same.
- From `expanded` to `large`, the resolved category changes from `medium`
  to `large`. The new key starts a transition.

Two categories can use the same callback and still have different keys
if each category explicitly defines its builder. Conversely, replacing the
callback for the same resolved category updates the layout in place.

The resolved category can also change at a fixed width. For example, if
an `expanded` window currently falls back to `medium` and you supply an
`expanded` builder, the key changes from `medium` to `expanded`.

**Customize the animation**

You can customize the transition duration, animation curves, and transition
builder. This example uses a scale transition in place of the default fade.

```dart
ResponsiveWindowBuilder.animated(
  duration: const Duration(milliseconds: 300),
  switchInCurve: Curves.easeOutCubic,
  switchOutCurve: Curves.easeInCubic,
  transitionBuilder: (child, animation) {
    return ScaleTransition(
      scale: animation,
      child: child,
    );
  },
  compact: (context, windowData) {
    return const Center(child: Text('Compact layout'));
  },
  expanded: (context, windowData) {
    return const Center(child: Text('Expanded layout'));
  },
)
```

Additional animation parameters are available:

| Parameter | Description | Default |
|---|---|---|
| `duration` | Duration of the incoming transition | `220 ms` |
| `reverseDuration` | Duration of the outgoing transition | `null` (uses `duration`) |
| `switchInCurve` | Curve used for the incoming transition | `Curves.easeOutCubic` |
| `switchOutCurve` | Curve used for the outgoing transition | `Curves.easeInCubic` |
| `transitionBuilder` | Builds the transition for each child | `AnimatedSwitcher.defaultTransitionBuilder` |
| `layoutBuilder` | Arranges the current and outgoing children | `AnimatedSwitcher.defaultLayoutBuilder` |

You can configure a separate duration for the outgoing transition:

```dart
ResponsiveWindowBuilder.animated(
  duration: const Duration(milliseconds: 300),
  reverseDuration: const Duration(milliseconds: 180),
  compact: (context, windowData) {
    return const Center(child: Text('Compact layout'));
  },
  expanded: (context, windowData) {
    return const Center(child: Text('Expanded layout'));
  },
)
```

You can also customize how the current and outgoing widgets are positioned
during the transition:

```dart
ResponsiveWindowBuilder.animated(
  layoutBuilder: (currentChild, previousChildren) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        ...previousChildren,
        if (currentChild != null) currentChild,
      ],
    );
  },
  compact: (context, windowData) {
    return const Center(child: Text('Compact layout'));
  },
  expanded: (context, windowData) {
    return const Center(child: Text('Expanded layout'));
  },
)
```

The `layoutBuilder` receives the current child and any outgoing children that
are still participating in animations. In this example, the stack aligns
them at the top center, which is useful when the layouts have different
heights.

#### Local widget state

The non-animated `ResponsiveWindowBuilder` returns the selected builder's widget
directly.

Flutter may preserve local `State` when switching responsive categories if the
previous and new widgets have compatible runtime types and keys at the same
position in the widget tree.

For example, if both builders return the same `StatefulWidget` type without
different keys, Flutter can reuse the existing `State` even when the selected
builder changes.

If the layouts use incompatible widget types or keys, Flutter replaces the
corresponding elements and their local state is not preserved.

For predictable state ownership across substantially different layouts, manage
important state outside the replaceable responsive subtree.

**State during animated transitions**

The animated builder uses distinct keys for different resolved categories.

When the resolved category changes, Flutter creates a new keyed subtree for
the incoming layout.

The outgoing subtree may remain temporarily mounted while its animation
finishes, but its local state is not transferred to the new subtree.

When resizing between categories that resolve to the same fallback builder,
the effective key remains unchanged. Compatible local state can therefore
be preserved.

If state must survive a transition between different resolved categories,
keep it outside the replaceable layout subtree.

Since both layouts can be mounted at the same time, avoid assigning the
same `GlobalKey` to widgets in the incoming and outgoing layouts.

**Pointer events during a transition**

An outgoing control can still receive a tap while it fades out if the
incoming layout leaves that area uncovered. If only the current layout
should receive pointer events, you can supply the following function as
the `layoutBuilder` of `ResponsiveWindowBuilder.animated`.

```dart
Widget currentOnly(Widget? current, List<Widget> previous) {
  return Stack(
    alignment: Alignment.center,
    children: [
      for (final child in previous)
        IgnorePointer(key: child.key, child: child),
      if (current != null)
        IgnorePointer(key: current.key, ignoring: false, child: current),
    ],
  );
}
```

Using a keyed wrapper for each child lets Flutter keep the same wrapper
when the current layout starts fading out. `IgnorePointer` blocks pointer
events on the outgoing layouts while they remain visible. Keyboard focus
is independent of pointer handling.

## Advanced Scope Usage

The primary and recommended usage is to place `ResponsiveWindow` at the app
level, above `MaterialApp`, `CupertinoApp`, or `WidgetsApp`.

`ResponsiveWindow` uses Flutter's `LayoutBuilder`, so it reads the layout
constraints provided by its parent.

In most apps, the app-level `ResponsiveWindow` is all you need.

In advanced cases, you can place another `ResponsiveWindow` inside a specific
subtree. A local scope is useful when a subtree has its own bounded width
and height or needs a different set of breakpoints.

If the local subtree receives the same width and height constraints as the app
window and uses the same breakpoints, the extra `ResponsiveWindow` is usually
unnecessary.

For example, a local scope can be used for a panel whose responsive layout
should be based on the panel's available size rather than the full app window.

```dart
Center(
  child: SizedBox(
    width: 500,
    height: 700,
    child: ResponsiveWindow(
      child: Builder(
        builder: (context) {
          final ResponsiveWindowCategory category = context.windowCategory;

          return Text('Panel category: $category');
        },
      ),
    ),
  ),
)
```

In this example, `Center` allows the `SizedBox` to be smaller than the
available space. If the parent has enough room, the local scope receives
`500 × 700` logical pixels. A smaller parent can constrain it further.

At width `500`, the panel is `compact` when using the default breakpoints.

The `Builder` provides a `BuildContext` below the local `ResponsiveWindow`.
Reading the category from a context above that scope would still give you
the category of the outer window.

**Using different breakpoints in a local scope**

Each `ResponsiveWindow` has its own breakpoints. If you omit `breakpoints`
on the inner scope, it uses `ResponsiveWindowBreakpoints.material3` even
when the outer scope has custom breakpoints.

For example, suppose the outer scope uses `compact: 640` and the inner
scope uses the default breakpoints. At the same width of `620` logical
pixels, the outer scope is `compact` and the inner scope is `medium`.

If both scopes should use the same custom breakpoints, pass the same
configuration to each `ResponsiveWindow`.

**Reading from the nearest scope**

`ResponsiveWindow` cannot be placed inside a subtree where the available width
or height constraints are unbounded.

When multiple `ResponsiveWindow` widgets exist in the widget tree, accessors
always read from the nearest one.

For example:

```dart
final ResponsiveWindowData windowData = context.windowData;

final ResponsiveWindowCategory category = context.windowCategory;

final ResponsiveWindowAspect aspect = context.windowAspect;
```

Each expression reads from the nearest responsive scope relative to its
`BuildContext`.

Dependencies established on an inner scope are independent of notifications
from an outer responsive scope.

This makes local responsive scopes useful for independently sized components,
while preserving the app-level scope for the rest of the application.

## Native Windows

`ResponsiveWindow` does not manage native desktop window behavior.

It only reads the available Flutter layout constraints and provides responsive
window data to the widget subtree.

For desktop apps, use a dedicated window management package when you need to
configure the native window size, minimum size, title, or position.

## Extension Conflicts

This package exposes a `BuildContext` extension that enables:

```dart
final ResponsiveWindowData windowData = context.windowData;
```

The same extension also provides:

```dart
final ResponsiveWindowCategory category = context.windowCategory;

final ResponsiveWindowAspect aspect = context.windowAspect;
```

If another imported extension exposes getters with the same names on
`BuildContext`, accessing those getters may become ambiguous in that file.

In that case, hide this package extension from the import:

```dart
import 'package:responsive_window/responsive_window.dart'
    hide BuildContextResponsiveWindow;
```

Then use the core API directly:

```dart
final ResponsiveWindowData windowData = ResponsiveWindow.of(context);

final ResponsiveWindowCategory category =
    ResponsiveWindow.categoryOf(context);

final ResponsiveWindowAspect aspect =
    ResponsiveWindow.aspectOf(context);
```

The static API provides the same dependency behavior as the corresponding
extension getters.

Hiding `BuildContextResponsiveWindow` leaves the separate
`ResponsiveWindowNumericValue` extension available. You can continue to
use `interpolate(context)` and `interpolateWith(windowData)` in that file.

## Migrating from 2.x to 3.0.0

In version 3.0.0, the static methods for reading responsive window data
moved from `ResponsiveWindowData` to `ResponsiveWindow`.

If you use these methods directly, update the class name at each call site.

| 2.x | 3.0.0 |
|---|---|
| `ResponsiveWindowData.of(context)` | `ResponsiveWindow.of(context)` |
| `ResponsiveWindowData.maybeOf(context)` | `ResponsiveWindow.maybeOf(context)` |

If you use `context.windowData` or `context.maybeWindowData`, you can keep
those calls unchanged. They still read the complete data from the nearest
responsive scope.

**Checking local layout constraints**

Both dimensions must be bounded. Previously, an assertion checked this
requirement in debug builds. Version 3.0.0 reports a `FlutterError` during
layout in all build modes when either dimension is unbounded. If a local
scope is inside a scrollable, give it a finite extent on the scrolling axis
or move the scope above the scrollable.

**Resolving values**

Existing calls to `resolveWith(windowData)` from version 2.1.2 continue to
work. If you already have a `ResponsiveWindowCategory`, you can now pass
it to `resolveFor(category)`.

`resolve(context)` keeps the same signature and fallback rules. It now
establishes a dependency only on the responsive category.

For example, resizing a window from `900` to `950` logical pixels keeps
it in the `expanded` category with the default breakpoints. A widget that
only calls `resolve(context)` will no longer receive a notification from
the responsive scope for that change.

If the widget also needs the exact width, read `context.windowData` in
that widget. If you want a numeric value to adjust gradually as the width
changes, see [Interpolate responsive values](#interpolate-responsive-values).

## FAQ

#### What is the recommended way to use `ResponsiveWindow`?

Place `ResponsiveWindow` above your root app widget, usually wrapping
`MaterialApp`, `CupertinoApp`, or `WidgetsApp`.

This creates an app-level responsive window scope, allowing widgets below it to
read `ResponsiveWindowData` from `BuildContext`.

Local `ResponsiveWindow` scopes are supported for advanced cases, but the
primary usage is at the app level.

#### Is this package a replacement for `MediaQuery`?

No. `ResponsiveWindow` provides a responsive window data scope with width
categories, breakpoints, aspect helpers, and responsive value resolution.

Use `MediaQuery` when you need Flutter view metrics such as padding, view
insets, text scale, device pixel ratio, platform brightness, or
accessibility-related information.

#### What is the difference between `windowData`, `windowCategory`, and `windowAspect`?

Choose the accessor based on what should update your widget.

`context.windowData` depends on the complete responsive window data.

`context.windowCategory` depends only on the responsive width category.

`context.windowAspect` depends only on the geometric aspect.

For example, if a window changes width while remaining in the same category,
a widget depending only on `windowCategory` is not notified by the responsive
window provider.

Similarly, if dimensions change without changing the geometric aspect, a
widget depending only on `windowAspect` is not notified by the provider.

Use the most specific accessor that provides the information your widget needs.

#### Do selective dependencies prevent all unnecessary widget rebuilds?

No.

Selective dependencies avoid notifications from the responsive window provider
when the specific category or aspect being observed has not changed.

Widgets can still rebuild because of parent updates, local state changes,
or dependencies on other inherited widgets.

For example, a widget using `context.windowCategory` can still rebuild when
its parent rebuilds, even if the responsive category remains unchanged.

Selective dependencies optimize inherited notifications rather than preventing
all widget rebuilds.

#### Why can a widget rebuild when the resolved responsive value stays the same?

`resolve(context)` observes the current category. Two different categories
can resolve to the same value.

For example, consider the following configuration.

```dart
final double padding = const ResponsiveWindowValue<double>(
  compact: 16,
  expanded: 24,
).resolve(context);
```

With the default breakpoints, increasing the width from `590` to `610` logical
pixels changes the category from `compact` to `medium`. The provider notifies
the widget because the category changed. The padding remains `16` because
`medium` falls back to `compact`.

#### What is the difference between `resolve()`, `resolveWith()`, and `resolveFor()`?

Use `resolve(context)` when you want to read the current category from the
nearest responsive scope and be notified when that category changes.

Use `resolveWith(windowData)` when you already have `ResponsiveWindowData`,
for example inside a `ResponsiveWindowBuilder` callback.

Use `resolveFor(category)` when you already have a `ResponsiveWindowCategory`.

The method also works without a widget tree:

```dart
final int columns = const ResponsiveWindowValue<int>(
  compact: 1,
  medium: 2,
  expanded: 3,
).resolveFor(ResponsiveWindowCategory.expanded);
```

Both `resolveWith` and `resolveFor` use the argument you supply. Neither
method reads a `BuildContext` or establishes an inherited dependency.

#### What is the difference between responsive value resolution and interpolation?

Resolution selects a configured value for the current category, using the
nearest smaller configured category as a fallback.

Interpolation calculates a numeric value based on where the available
width falls between two configured reference points.

For example, suppose you configure `compact: 12`, `medium: 16`, and
`expanded: 24`. At width `720` with the default breakpoints, `resolve`
returns `16` and `interpolate` returns `20`.

Use resolution when a value should change in steps, such as the number of
columns in a grid. Use interpolation when the value should change gradually,
such as the padding around that grid.

#### What happens when a category is omitted during interpolation?

Interpolation skips categories that have no configured value.

For example, suppose you use the default breakpoints and configure
`compact: 12` and `expanded: 24`. The padding increases gradually from
`12` at width `0` to `24` at width `840`. Omitting `medium` allows the
padding to change throughout that interval, including at compact widths.

Once the width reaches the last configured reference point, the value
stays constant.

#### How can I keep an interpolated value constant until a specific breakpoint?

Set the same value at both ends of the interval you want to keep constant.

```dart
final double padding = const ResponsiveWindowValue<double>(
  compact: 12,
  medium: 12,
  expanded: 24,
).interpolate(context);
```

With the default breakpoints, the padding stays at `12` through width `600`.
It then increases gradually until it reaches `24` at width `840`.

#### Does interpolation animate responsive value changes?

No. Interpolation calculates a value from the width available at the time
of the call. When you drag the edge of a desktop window, the intermediate
widths produce intermediate values.

If the window jumps directly from one width to another, the calculated
value changes immediately. Use `ResponsiveWindowBuilder.animated` when you
want a timed transition between responsive layouts.

#### Which changes notify a widget that uses `interpolate(context)`?

The calculation requires the exact width and the configured breakpoints.
The category alone cannot tell you how far the width is between two
reference points.

`interpolate(context)` tracks width and breakpoints. A change in height
alone does not trigger a notification through this dependency.

If the same widget also reads `context.windowData`, it still receives
notifications for height changes through that complete dependency.

If you already have the data, use `interpolateWith(windowData)` to calculate
the value without adding a dependency.

#### Do custom breakpoints change the meaning of the category names?

No. Custom breakpoints change the upper width boundaries used to classify each
category, but the category order remains the same.

`compact`, `medium`, `expanded`, `large`, and `extraLarge` still represent an
ordered progression from the smallest width category to the largest one.

#### Why is `compact` required in `ResponsiveWindowValue` and `ResponsiveWindowBuilder`?

`compact` is required because it works as the base fallback.

When a value or builder is not provided for the current category, the package
falls back to the nearest smaller configured category. This keeps responsive
resolution predictable and ensures that every category can resolve to a value or
builder.

For numeric interpolation, `compact` also supplies the first reference
value at width `0`.

#### How does `ResponsiveWindowBuilder.animated` decide when to animate?

`ResponsiveWindowBuilder.animated` uses the category that supplies the
builder after fallback as the key for the current layout. A transition
starts when that resolved category changes.

When a category has no builder, the resolved category is the nearest
smaller category that defines one.

For example, if `expanded` has no builder and falls back to `medium`, resizing
between `medium` and `expanded` does not trigger a transition because the same
builder is still being used.

If both `medium` and `expanded` have their own builders, resizing between
`medium` and `expanded` does trigger a transition because the resolved category
changes.

This remains true even when both categories use the same callback. Replacing
a callback while keeping the same resolved category updates the current
layout without starting a new transition.

#### Does `ResponsiveWindowBuilder` preserve local widget state when switching responsive layouts?

It depends on whether Flutter can reuse the existing widget element.

The non-animated `ResponsiveWindowBuilder` returns the selected widget directly.

Flutter can preserve local `State` when the selected builders return compatible
widgets at the same position, with the same runtime type and compatible keys.

For example, if both the `compact` and `medium` builders return the same
`StatefulWidget` type without different keys, Flutter may reuse that widget's
existing `State` when the responsive category changes.

However, when the selected layouts use incompatible widget types or keys,
Flutter replaces the affected elements, and their local state is lost.

`ResponsiveWindowBuilder.animated` uses keyed subtrees based on the category
that supplies the builder after fallback.

When that resolved category changes, the incoming layout receives a different
key and a new subtree.

The previous subtree can remain mounted temporarily during the outgoing
animation, but its state is not transferred to the incoming subtree.

When different width categories resolve to the same configured fallback builder,
the effective key remains the same, allowing compatible local state to remain
preserved.

For state that must survive changes between substantially different responsive
layouts, manage that state outside the replaceable subtree and provide it to the
new layout.

This can be done using state management techniques with `ValueNotifier`,
`InheritedWidget`, or external solutions such as Riverpod, Bloc, or Provider.

#### Can I read responsive window data when no `ResponsiveWindow` ancestor is guaranteed?

Yes. Use `ResponsiveWindow.maybeOf(context)` or `context.maybeWindowData`
when a `ResponsiveWindow` may not exist above the current context.

For category-only access, use:

```dart
final ResponsiveWindowCategory? category =
    ResponsiveWindow.maybeCategoryOf(context);
```

Or:

```dart
final ResponsiveWindowCategory? category = context.maybeWindowCategory;
```

For aspect-only access, use:

```dart
final ResponsiveWindowAspect? aspect =
    ResponsiveWindow.maybeAspectOf(context);
```

Or:

```dart
final ResponsiveWindowAspect? aspect = context.maybeWindowAspect;
```

All optional accessors return `null` when there is no responsive scope.

Use `context.windowData`, `context.windowCategory`, `context.windowAspect`,
or their required static equivalents only when a `ResponsiveWindow` ancestor
is certain to exist.

Required accessors throw a `FlutterError` when the scope is missing.

#### Can I use multiple `ResponsiveWindow` scopes?

Yes.

The recommended setup is a single app-level scope, but nested scopes are
supported when a subtree needs its own responsive classification based on
different layout constraints or custom breakpoints.

Each consumer reads from the nearest `ResponsiveWindow` ancestor.

For example, a narrow panel inside a large desktop window can be classified
as `compact` locally while the app-level scope is classified as `large`.

Two scopes with the same dimensions can also produce different categories
when their breakpoints differ. Each scope uses the default breakpoints
unless you pass its own `breakpoints` configuration.

#### Why am I getting a `FlutterError` about unbounded constraints?

`ResponsiveWindow` requires bounded width and height constraints in all
build modes. The error includes the constraints received from the parent.

For example, a vertical `SingleChildScrollView` gives its child unbounded
height. Place the scope above the scroll view to observe the available
window, or give the local scope a finite height inside the scroll view.

For local responsive scopes, place `ResponsiveWindow` only when the parent
defines a finite area for the subtree.

#### Why does `ResponsiveWindow` require bounded height if categories are based on width?

The responsive category is based on width, but `ResponsiveWindowData` also
provides the current height, Flutter `Size`, and geometric aspect.

Because of that, `ResponsiveWindow` requires both width and height to be bounded
so the window data remains complete and predictable.

## Additional Information

Issues and feature requests can be reported on GitHub.

Contributions are welcome.

If you find this package useful,
please consider giving it a like.
