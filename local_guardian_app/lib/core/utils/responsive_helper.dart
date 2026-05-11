import 'package:flutter/material.dart';

enum DeviceType {
  phone,
  tablet,
  desktop,
  tv,
}

enum DevicePlatform {
  android,
  ios,
  harmonyos,
  windows,
  macos,
  linux,
  web,
}

class DeviceInfo {
  final DeviceType type;
  final DevicePlatform platform;
  final double screenWidth;
  final double screenHeight;
  final bool isLandscape;

  const DeviceInfo({
    required this.type,
    required this.platform,
    required this.screenWidth,
    required this.screenHeight,
    required this.isLandscape,
  });

  bool get isMobile => type == DeviceType.phone || type == DeviceType.tablet;
  bool get isDesktop => type == DeviceType.desktop;
  bool get isTablet => type == DeviceType.tablet;
  bool get isPhone => type == DeviceType.phone;

  double get shorterSide => screenWidth < screenHeight ? screenWidth : screenHeight;
  double get longerSide => screenWidth > screenHeight ? screenWidth : screenHeight;

  static DeviceInfo get current {
    final size = WidgetsBinding.instance.platformDispatcher.views.first.physicalSize;
    final devicePixelRatio = WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
    
    final screenWidth = size.width / devicePixelRatio;
    final screenHeight = size.height / devicePixelRatio;
    final isLandscape = screenWidth > screenHeight;

    DeviceType type;
    if (screenWidth >= 1200) {
      type = DeviceType.desktop;
    } else if (screenWidth >= 600) {
      type = DeviceType.tablet;
    } else {
      type = DeviceType.phone;
    }

    return DeviceInfo(
      type: type,
      platform: _getCurrentPlatform(),
      screenWidth: screenWidth,
      screenHeight: screenHeight,
      isLandscape: isLandscape,
    );
  }

  static DevicePlatform _getCurrentPlatform() {
    return DevicePlatform.android;
  }

  @override
  String toString() {
    return 'DeviceInfo(type: $type, platform: $platform, '
        'size: ${screenWidth}x$screenHeight, landscape: $isLandscape)';
  }
}

class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, DeviceInfo deviceInfo) builder;

  const ResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final deviceInfo = _calculateDeviceInfo(constraints);
        return builder(context, deviceInfo);
      },
    );
  }

  DeviceInfo _calculateDeviceInfo(BoxConstraints constraints) {
    final screenWidth = constraints.maxWidth;
    final screenHeight = constraints.maxHeight;
    final isLandscape = screenWidth > screenHeight;

    DeviceType type;
    if (screenWidth >= 1200) {
      type = DeviceType.desktop;
    } else if (screenWidth >= 600) {
      type = DeviceType.tablet;
    } else {
      type = DeviceType.phone;
    }

    return DeviceInfo(
      type: type,
      platform: DeviceInfo.current.platform,
      screenWidth: screenWidth,
      screenHeight: screenHeight,
      isLandscape: isLandscape,
    );
  }
}

class ResponsiveHelper {
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 1200;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1200;
  }

  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  static double screenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double screenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static T responsive<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    final width = screenWidth(context);
    if (width >= 1200 && desktop != null) {
      return desktop;
    } else if (width >= 600 && tablet != null) {
      return tablet;
    }
    return mobile;
  }

  static BreakpointType getBreakpoint(BuildContext context) {
    final width = screenWidth(context);
    if (width >= 1200) {
      return BreakpointType.desktop;
    } else if (width >= 600) {
      return BreakpointType.tablet;
    }
    return BreakpointType.mobile;
  }
}

enum BreakpointType {
  mobile,
  tablet,
  desktop,
}

class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1200) {
          return desktop ?? tablet ?? mobile;
        } else if (constraints.maxWidth >= 600) {
          return tablet ?? mobile;
        }
        return mobile;
      },
    );
  }
}

class ResponsiveGridView extends StatelessWidget {
  final List<Widget> children;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;
  final double spacing;
  final double runSpacing;

  const ResponsiveGridView({
    super.key,
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 3,
    this.spacing = 16,
    this.runSpacing = 16,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int columns;
        if (constraints.maxWidth >= 1200) {
          columns = desktopColumns;
        } else if (constraints.maxWidth >= 600) {
          columns = tabletColumns;
        } else {
          columns = mobileColumns;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: runSpacing,
            childAspectRatio: 1.5,
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}
