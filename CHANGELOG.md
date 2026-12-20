## 3.1.0

* FEAT: add `ResponsiveWindowBreakpoints.validated()` to validate runtime configuration in all build modes
* FIX: render example navigation icons without the Material Icons font
* DOCS: demonstrate category selection, fallback, and interpolation with a working product grid
* DOCS: explain runtime breakpoint validation and handling invalid configuration
* DOCS: show how to select a `WidgetBuilder` using only the current category
* DOCS: clarify responsive dependencies, fallback keys, and interpolation in the API and implementation
* TEST: cover invalid bounds, fractional breakpoints, and runtime reclassification
* TEST: compare category-only layout selection with full-data builder updates
* TEST: check focus and semantics isolation with a custom animated layout
* TEST: verify that navigation preserves the selected page across the expanded breakpoint
* CHORE: run the unified test suite on stable Flutter and in a Flutter 3.10.0 consumer project

## 3.0.0

* BREAKING: move `of()` and `maybeOf()` from `ResponsiveWindowData` to `ResponsiveWindow`
* BREAKING: report a `FlutterError` for unbounded width or height in all build modes
* FEAT: add linear interpolation for numeric values with `interpolate(context)` and `interpolateWith(windowData)`
* FEAT: support selective dependencies on window category, aspect, or both using Flutter's `InheritedModel`
* FEAT: make `ResponsiveWindowValue.resolve(context)` depend only on the current window category
* FEAT: make `interpolate(context)` depend only on width and breakpoints
* FEAT: add `ResponsiveWindow.categoryOf()` and `ResponsiveWindow.maybeCategoryOf()`
* FEAT: add `BuildContext.windowCategory` and `BuildContext.maybeWindowCategory`
* FEAT: add `ResponsiveWindow.aspectOf()` and `ResponsiveWindow.maybeAspectOf()`
* FEAT: add `BuildContext.windowAspect` and `BuildContext.maybeWindowAspect`
* FEAT: add `ResponsiveWindowValue.resolveFor(category)` for resolution without window data or context
* FEAT: add `isAtLeast()`, `isAtMost()`, and `isBetween()` to `ResponsiveWindowCategory`
* FEAT: add `isBetween()` to `ResponsiveWindowData`
* REFACTOR: simplify fallback resolution for responsive values and builders
* REFACTOR: centralize category comparisons in `ResponsiveWindowCategory`
* DOCS: add a migration guide from 2.x to 3.0.0
* DOCS: explain numeric interpolation, omitted categories, and custom breakpoints
* DOCS: document selective dependencies and value resolution in the README and public API
* DOCS: clarify how resolved categories affect animated transitions and local widget state
* DOCS: show how to block pointer events on outgoing layouts during transitions
* DOCS: display fractional window dimensions in the example app
* TEST: cover linear interpolation across all 16 combinations of optional categories
* TEST: cover interpolation with custom breakpoints, repeated values, and non-finite inputs
* TEST: verify that interpolation ignores height-only changes and tracks width within a category
* TEST: cover unbounded constraints and zero-sized responsive scopes
* TEST: cover selective and combined dependencies, breakpoint updates, and nested scopes
* TEST: cover breakpoint boundaries and value equality
* TEST: cover category comparisons, inclusive ranges, and reversed bounds
* TEST: cover explicit value resolution and builder fallback behavior
* TEST: cover animated transitions, local state preservation, and scope removal
* TEST: cover pointer interaction with outgoing layouts during a fade
* CHORE: update the package description to highlight selective updates and numeric interpolation
* CHORE: remove the unused `uses-material-design` flag

## 2.1.2

* DOCS: document local state behavior when switching responsive layouts
* DOCS: improve public API documentation for responsive builder state behavior
* TEST: add coverage for local state behavior in responsive builders
* TEST: add coverage for nested responsive window scopes
* CHORE: add pub.dev topics

## 2.1.1

* DOCS: add README FAQ
* DOCS: add README badges

## 2.1.0

* FEAT: add responsive window aspect classification
* FEAT: add `isLandscape`, `isPortrait`, and `isSquare` helpers
* DOCS: document responsive window aspect usage
* DOCS: update example to display the current window aspect
* TEST: add coverage for responsive window aspect behavior

## 2.0.1

* DOCS: improve README documentation and inline API formatting
* DOCS: improve public API documentation for default and custom breakpoints

## 2.0.0

* BREAKING: replace individual `ResponsiveWindow` breakpoint parameters with `ResponsiveWindowBreakpoints`
* BREAKING: replace individual `ResponsiveWindowData` breakpoint constructor parameters with `breakpoints`
* FEAT: add `ResponsiveWindowBreakpoints` with Material Design 3-inspired preset
* FEAT: add `isAtLeast` and `isAtMost` category helpers
* FEAT: add debug-friendly `toString` output for responsive data and breakpoints
* REFACTOR: centralize breakpoint validation and width classification
* REFACTOR: reduce default animated builder transition duration to 220ms
* DOCS: update breakpoint configuration documentation
* DOCS: explain category helper usage
* DOCS: clarify `ResponsiveWindowValue<Widget>` versus `ResponsiveWindowBuilder`
* TEST: add coverage for breakpoint configuration
* TEST: add coverage for category comparison helpers

## 1.1.1

* FIX: validate responsive breakpoints
* FIX: assert bounded responsive window constraints
* DOCS: clarify breakpoint requirements
* DOCS: clarify local responsive scope constraints
* TEST: add coverage for breakpoint and constraint assertions

## 1.1.0

* FEAT: add responsive value resolution with breakpoint fallbacks
* FEAT: add responsive widget builder
* FEAT: add animated responsive widget builder
* DOCS: document responsive values and builders
* TEST: add coverage for responsive values and builders

## 1.0.3

* DOCS: clarify local ResponsiveWindow constraint guidance

## 1.0.2

* DOCS: clarify advanced responsive window scope usage
* DOCS: improve README native window guidance

## 1.0.1

* DOCS: refine README overview
* DOCS: remove top-level changelog title
* CHORE: remove empty Flutter configuration from pubspec

## 1.0.0

* FEAT: add app-level responsive window scope
* FEAT: add Material Design 3-inspired width breakpoints
* FEAT: add `ResponsiveWindowCategory` for responsive width categories
* FEAT: add `ResponsiveWindowData` with width, height, size, category, and boolean helpers
* FEAT: add `BuildContext` accessors for responsive window data
* FEAT: add support for custom width breakpoints
* DOCS: add README usage documentation
* DOCS: add public API documentation
* DOCS: add example app
