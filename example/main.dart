import 'package:flutter/material.dart';
import 'package:responsive_window/responsive_window.dart';

/// Runs the example with a single app-level responsive scope.
void main() {
  runApp(
    // ResponsiveWindow should wrap the root app widget.
    // It uses ResponsiveWindowBreakpoints.material3 by default.
    const ResponsiveWindow(
      child: App(),
    ),
  );
}

/// Demonstrates responsive layouts with Material navigation.
class App extends StatelessWidget {
  /// Creates the example app.
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Responsive Window Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

/// Keeps the selected page when navigation moves between the bottom and side.
class HomePage extends StatefulWidget {
  /// Creates the responsive home page.
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Responsive Window Example'),
      ),
      body: SafeArea(
        child: ResponsiveWindowBuilder.animated(
          // This animates when the category that supplies the selected builder
          // changes after fallback resolution.
          compact: (context, windowData) {
            return _BottomNavigationLayout(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _handleDestinationSelected,
              child: _ExampleIndexedStack(selectedIndex: _selectedIndex),
            );
          },
          expanded: (context, windowData) {
            return _RailNavigationLayout(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _handleDestinationSelected,
              child: _ExampleIndexedStack(selectedIndex: _selectedIndex),
            );
          },
        ),
      ),
    );
  }

  void _handleDestinationSelected(int index) {
    if (index == _selectedIndex) {
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }
}

class _ExampleIndexedStack extends StatelessWidget {
  const _ExampleIndexedStack({
    required this.selectedIndex,
  });

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: selectedIndex,
      children: const [
        _WindowDataPage(),
        _ResponsiveBuilderPage(),
        _AnimatedResponsiveBuilderPage(),
      ],
    );
  }
}

class _WindowDataPage extends StatelessWidget {
  const _WindowDataPage();

  @override
  Widget build(BuildContext context) {
    final ResponsiveWindowData windowData = context.windowData;

    return _WindowDataCardPage(
      title: 'Current window data',
      description:
          'This page reads ResponsiveWindowData directly from context.',
      windowData: windowData,
      color: _windowCategoryColor(windowData.category),
      footer: _LayoutMessage(windowData: windowData),
    );
  }
}

class _ResponsiveBuilderPage extends StatelessWidget {
  const _ResponsiveBuilderPage();

  @override
  Widget build(BuildContext context) {
    return ResponsiveWindowBuilder(
      // Only compact and expanded are provided.
      //
      // medium falls back to compact.
      // large and extraLarge fall back to expanded.
      compact: (context, windowData) {
        return _WindowDataCardPage(
          title: 'ResponsiveWindowBuilder',
          description: 'Compact builder selected. Medium uses this fallback.',
          windowData: windowData,
          color: _windowCategoryColor(windowData.category),
          footer: const Text('Builder fallback: compact -> compact/medium'),
        );
      },
      expanded: (context, windowData) {
        return _WindowDataCardPage(
          title: 'ResponsiveWindowBuilder',
          description:
              'Expanded builder selected. Large and extra-large use this fallback.',
          windowData: windowData,
          color: _windowCategoryColor(windowData.category),
          footer: const Text(
            'Builder fallback: expanded -> expanded/large/extraLarge',
          ),
        );
      },
    );
  }
}

class _AnimatedResponsiveBuilderPage extends StatelessWidget {
  const _AnimatedResponsiveBuilderPage();

  @override
  Widget build(BuildContext context) {
    return ResponsiveWindowBuilder.animated(
      // compact, medium, and large are provided.
      //
      // expanded falls back to medium.
      // extraLarge falls back to large.
      compact: (context, windowData) {
        return _WindowDataCardPage(
          title: 'ResponsiveWindowBuilder.animated',
          description: 'Compact animated builder selected.',
          windowData: windowData,
          color: _windowCategoryColor(windowData.category),
          footer: const Text('Animated builder: compact'),
        );
      },
      medium: (context, windowData) {
        return _WindowDataCardPage(
          title: 'ResponsiveWindowBuilder.animated',
          description:
              'Medium animated builder selected. Expanded uses this fallback.',
          windowData: windowData,
          color: _windowCategoryColor(windowData.category),
          footer: const Text('Animated builder: medium/expanded'),
        );
      },
      large: (context, windowData) {
        return _WindowDataCardPage(
          title: 'ResponsiveWindowBuilder.animated',
          description:
              'Large animated builder selected. Extra-large uses this fallback.',
          windowData: windowData,
          color: _windowCategoryColor(windowData.category),
          footer: const Text('Animated builder: large/extraLarge'),
        );
      },
    );
  }
}

class _BottomNavigationLayout extends StatelessWidget {
  const _BottomNavigationLayout({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.child,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: child),
        NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          destinations: const [
            NavigationDestination(
              icon: _ExampleIcon(_IconType.data),
              selectedIcon: _ExampleIcon(_IconType.data, selected: true),
              label: 'Data',
            ),
            NavigationDestination(
              icon: _ExampleIcon(_IconType.builder),
              selectedIcon: _ExampleIcon(_IconType.builder, selected: true),
              label: 'Builder',
            ),
            NavigationDestination(
              icon: _ExampleIcon(_IconType.animated),
              selectedIcon: _ExampleIcon(_IconType.animated, selected: true),
              label: 'Animated',
            ),
          ],
        ),
      ],
    );
  }
}

class _RailNavigationLayout extends StatelessWidget {
  const _RailNavigationLayout({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.child,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        NavigationRail(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          labelType: NavigationRailLabelType.all,
          destinations: const [
            NavigationRailDestination(
              icon: _ExampleIcon(_IconType.data),
              selectedIcon: _ExampleIcon(_IconType.data, selected: true),
              label: Text('Data'),
            ),
            NavigationRailDestination(
              icon: _ExampleIcon(_IconType.builder),
              selectedIcon: _ExampleIcon(_IconType.builder, selected: true),
              label: Text('Builder'),
            ),
            NavigationRailDestination(
              icon: _ExampleIcon(_IconType.animated),
              selectedIcon: _ExampleIcon(_IconType.animated, selected: true),
              label: Text('Animated'),
            ),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(child: child),
      ],
    );
  }
}

class _WindowDataCardPage extends StatelessWidget {
  const _WindowDataCardPage({
    required this.title,
    required this.description,
    required this.windowData,
    required this.color,
    required this.footer,
  });

  final String title;
  final String description;
  final ResponsiveWindowData windowData;
  final Color color;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final EdgeInsetsGeometry pagePadding =
        const ResponsiveWindowValue<EdgeInsetsGeometry>(
      compact: EdgeInsets.all(24),
      medium: EdgeInsets.all(36),
      expanded: EdgeInsets.all(48),
    ).resolveFor(windowData.category);

    final EdgeInsetsGeometry cardPadding = windowData.isAtLeast(
      ResponsiveWindowCategory.expanded,
    )
        ? const EdgeInsets.all(48)
        : const EdgeInsets.all(24);

    final Color foregroundColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : Colors.black;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: pagePadding,
          sliver: SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Card(
                color: color,
                child: Padding(
                  padding: cardPadding,
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: foregroundColor),
                    textAlign: TextAlign.center,
                    child: IconTheme.merge(
                      data: IconThemeData(color: foregroundColor),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: foregroundColor),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(description),
                          const SizedBox(height: 24),
                          Text(
                            'Width: ${windowData.width.toStringAsFixed(3)}',
                          ),
                          Text(
                            'Height: ${windowData.height.toStringAsFixed(3)}',
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Category: '
                            '${_windowCategoryLabel(windowData.category)}',
                          ),
                          Text(
                            'Aspect: '
                            '${_windowAspectLabel(windowData.aspect)}',
                          ),
                          const SizedBox(height: 24),
                          footer,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LayoutMessage extends StatelessWidget {
  const _LayoutMessage({
    required this.windowData,
  });

  final ResponsiveWindowData windowData;

  @override
  Widget build(BuildContext context) {
    if (windowData.isCompact) {
      return const Text('Use a compact layout.');
    }

    if (windowData.isMedium) {
      return const Text('Use a medium layout.');
    }

    if (windowData.isExpanded) {
      return const Text('Use an expanded layout.');
    }

    if (windowData.isLarge) {
      return const Text('Use a large layout.');
    }

    return const Text('Use an extra-large layout.');
  }
}

Color _windowCategoryColor(ResponsiveWindowCategory category) {
  return switch (category) {
    ResponsiveWindowCategory.compact => Colors.deepOrange,
    ResponsiveWindowCategory.medium => Colors.amber,
    ResponsiveWindowCategory.expanded => Colors.green,
    ResponsiveWindowCategory.large => Colors.blue,
    ResponsiveWindowCategory.extraLarge => Colors.deepPurple,
  };
}

String _windowCategoryLabel(ResponsiveWindowCategory category) {
  return switch (category) {
    ResponsiveWindowCategory.compact => 'Compact',
    ResponsiveWindowCategory.medium => 'Medium',
    ResponsiveWindowCategory.expanded => 'Expanded',
    ResponsiveWindowCategory.large => 'Large',
    ResponsiveWindowCategory.extraLarge => 'Extra Large',
  };
}

String _windowAspectLabel(ResponsiveWindowAspect aspect) {
  return switch (aspect) {
    ResponsiveWindowAspect.landscape => 'Landscape',
    ResponsiveWindowAspect.portrait => 'Portrait',
    ResponsiveWindowAspect.square => 'Square',
  };
}

// The example draws its own navigation icons so it can run without the
// Material Icons font. Each destination already provides its accessible label.
enum _IconType { data, builder, animated }

class _ExampleIcon extends StatelessWidget {
  const _ExampleIcon(this.type, {this.selected = false});

  final _IconType type;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final IconThemeData theme = IconTheme.of(context);

    return SizedBox.square(
      dimension: theme.size ?? 24,
      child: CustomPaint(
        painter: _ExampleIconPainter(
          type,
          selected,
          theme.color ?? Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _ExampleIconPainter extends CustomPainter {
  const _ExampleIconPainter(this.type, this.selected, this.color);

  final _IconType type;
  final bool selected;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round
      ..style = selected ? PaintingStyle.fill : PaintingStyle.stroke;

    // Draw on a 24-unit grid and scale it to the navigation theme's icon size.
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);

    switch (type) {
      case _IconType.data:
        canvas.drawRect(const Rect.fromLTWH(3, 12, 4, 8), paint);
        canvas.drawRect(const Rect.fromLTWH(10, 4, 4, 16), paint);
        canvas.drawRect(const Rect.fromLTWH(17, 8, 4, 12), paint);
      case _IconType.builder:
        canvas.drawRect(const Rect.fromLTWH(3, 3, 7, 18), paint);
        canvas.drawRect(const Rect.fromLTWH(13, 3, 8, 7), paint);
        canvas.drawRect(const Rect.fromLTWH(13, 13, 8, 8), paint);
      case _IconType.animated:
        final play = Path()
          ..moveTo(9, 4)
          ..lineTo(22, 12)
          ..lineTo(9, 20)
          ..close();
        canvas.drawPath(play, paint);
        paint.strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(3, 9), const Offset(5, 9), paint);
        canvas.drawLine(const Offset(2, 15), const Offset(5, 15), paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_ExampleIconPainter oldDelegate) {
    return type != oldDelegate.type ||
        selected != oldDelegate.selected ||
        color != oldDelegate.color;
  }
}
