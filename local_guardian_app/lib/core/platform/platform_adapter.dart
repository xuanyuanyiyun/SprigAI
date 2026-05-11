import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

abstract class PlatformAdapter {
  Future<void> initialize();
  Future<String> getAppDataDirectory();
  Future<String> getSecureStorageDirectory();
  bool get isDesktop;
  bool get isMobile;
  bool get isAndroid;
  bool get isIOS;
  bool get isHarmonyOS;
  bool get isWindows;
  bool get isMacOS;
  bool get isLinux;
  bool get isWeb;
  Future<void> setWindowSize(double width, double height);
  Future<void> setWindowTitle(String title);
  Future<void> minimizeWindow();
  Future<void> maximizeWindow();
  Future<void> closeWindow();
  Future<DeviceInfoResult> getDeviceInfo();
}

class DeviceInfoResult {
  final String deviceName;
  final String deviceModel;
  final String osVersion;
  final String platform;
  final bool isPhysicalDevice;
  final Map<String, dynamic> extraData;

  DeviceInfoResult({
    required this.deviceName,
    required this.deviceModel,
    required this.osVersion,
    required this.platform,
    required this.isPhysicalDevice,
    this.extraData = const {},
  });
}

class AndroidPlatformAdapter implements PlatformAdapter {
  @override
  bool get isDesktop => false;
  @override
  bool get isMobile => true;
  @override
  bool get isAndroid => true;
  @override
  bool get isIOS => false;
  @override
  bool get isHarmonyOS => false;
  @override
  bool get isWindows => false;
  @override
  bool get isMacOS => false;
  @override
  bool get isLinux => false;
  @override
  bool get isWeb => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<String> getAppDataDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  @override
  Future<String> getSecureStorageDirectory() async {
    return '';
  }

  @override
  Future<void> setWindowSize(double width, double height) async {}

  @override
  Future<void> setWindowTitle(String title) async {}

  @override
  Future<void> minimizeWindow() async {}

  @override
  Future<void> maximizeWindow() async {}

  @override
  Future<void> closeWindow() async {
    await SystemNavigator.pop();
  }

  @override
  Future<DeviceInfoResult> getDeviceInfo() async {
    return DeviceInfoResult(
      deviceName: 'Android Device',
      deviceModel: 'Unknown',
      osVersion: 'Android',
      platform: 'android',
      isPhysicalDevice: true,
    );
  }
}

class HarmonyOSPlatformAdapter implements PlatformAdapter {
  @override
  bool get isDesktop => false;
  @override
  bool get isMobile => true;
  @override
  bool get isAndroid => false;
  @override
  bool get isIOS => false;
  @override
  bool get isHarmonyOS => true;
  @override
  bool get isWindows => false;
  @override
  bool get isMacOS => false;
  @override
  bool get isLinux => false;
  @override
  bool get isWeb => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<String> getAppDataDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  @override
  Future<String> getSecureStorageDirectory() async {
    return '';
  }

  @override
  Future<void> setWindowSize(double width, double height) async {}

  @override
  Future<void> setWindowTitle(String title) async {}

  @override
  Future<void> minimizeWindow() async {}

  @override
  Future<void> maximizeWindow() async {}

  @override
  Future<void> closeWindow() async {
    await SystemNavigator.pop();
  }

  @override
  Future<DeviceInfoResult> getDeviceInfo() async {
    return DeviceInfoResult(
      deviceName: 'HarmonyOS Device',
      deviceModel: 'Unknown',
      osVersion: 'HarmonyOS',
      platform: 'harmonyos',
      isPhysicalDevice: true,
    );
  }
}

class IOSPlatformAdapter implements PlatformAdapter {
  @override
  bool get isDesktop => false;
  @override
  bool get isMobile => true;
  @override
  bool get isAndroid => false;
  @override
  bool get isIOS => true;
  @override
  bool get isHarmonyOS => false;
  @override
  bool get isWindows => false;
  @override
  bool get isMacOS => false;
  @override
  bool get isLinux => false;
  @override
  bool get isWeb => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<String> getAppDataDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  @override
  Future<String> getSecureStorageDirectory() async {
    return '';
  }

  @override
  Future<void> setWindowSize(double width, double height) async {}

  @override
  Future<void> setWindowTitle(String title) async {}

  @override
  Future<void> minimizeWindow() async {}

  @override
  Future<void> maximizeWindow() async {}

  @override
  Future<void> closeWindow() async {
    await SystemNavigator.pop();
  }

  @override
  Future<DeviceInfoResult> getDeviceInfo() async {
    return DeviceInfoResult(
      deviceName: 'iOS Device',
      deviceModel: 'Unknown',
      osVersion: 'iOS',
      platform: 'ios',
      isPhysicalDevice: true,
    );
  }
}

class WindowsPlatformAdapter implements PlatformAdapter {
  @override
  bool get isDesktop => true;
  @override
  bool get isMobile => false;
  @override
  bool get isAndroid => false;
  @override
  bool get isIOS => false;
  @override
  bool get isHarmonyOS => false;
  @override
  bool get isWindows => true;
  @override
  bool get isMacOS => false;
  @override
  bool get isLinux => false;
  @override
  bool get isWeb => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<String> getAppDataDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  @override
  Future<String> getSecureStorageDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/secure';
  }

  @override
  Future<void> setWindowSize(double width, double height) async {
    // Implemented via window_manager package
  }

  @override
  Future<void> setWindowTitle(String title) async {
    // Implemented via window_manager package
  }

  @override
  Future<void> minimizeWindow() async {
    // Implemented via window_manager package
  }

  @override
  Future<void> maximizeWindow() async {
    // Implemented via window_manager package
  }

  @override
  Future<void> closeWindow() async {
    exit(0);
  }

  @override
  Future<DeviceInfoResult> getDeviceInfo() async {
    return DeviceInfoResult(
      deviceName: 'Windows PC',
      deviceModel: 'Desktop',
      osVersion: 'Windows',
      platform: 'windows',
      isPhysicalDevice: true,
    );
  }
}

class MacOSPlatformAdapter implements PlatformAdapter {
  @override
  bool get isDesktop => true;
  @override
  bool get isMobile => false;
  @override
  bool get isAndroid => false;
  @override
  bool get isIOS => false;
  @override
  bool get isHarmonyOS => false;
  @override
  bool get isWindows => false;
  @override
  bool get isMacOS => true;
  @override
  bool get isLinux => false;
  @override
  bool get isWeb => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<String> getAppDataDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  @override
  Future<String> getSecureStorageDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/secure';
  }

  @override
  Future<void> setWindowSize(double width, double height) async {}

  @override
  Future<void> setWindowTitle(String title) async {}

  @override
  Future<void> minimizeWindow() async {}

  @override
  Future<void> maximizeWindow() async {}

  @override
  Future<void> closeWindow() async {
    exit(0);
  }

  @override
  Future<DeviceInfoResult> getDeviceInfo() async {
    return DeviceInfoResult(
      deviceName: 'Mac',
      deviceModel: 'Mac',
      osVersion: 'macOS',
      platform: 'macos',
      isPhysicalDevice: true,
    );
  }
}

class LinuxPlatformAdapter implements PlatformAdapter {
  @override
  bool get isDesktop => true;
  @override
  bool get isMobile => false;
  @override
  bool get isAndroid => false;
  @override
  bool get isIOS => false;
  @override
  bool get isHarmonyOS => false;
  @override
  bool get isWindows => false;
  @override
  bool get isMacOS => false;
  @override
  bool get isLinux => true;
  @override
  bool get isWeb => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<String> getAppDataDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  @override
  Future<String> getSecureStorageDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/secure';
  }

  @override
  Future<void> setWindowSize(double width, double height) async {}

  @override
  Future<void> setWindowTitle(String title) async {}

  @override
  Future<void> minimizeWindow() async {}

  @override
  Future<void> maximizeWindow() async {}

  @override
  Future<void> closeWindow() async {
    exit(0);
  }

  @override
  Future<DeviceInfoResult> getDeviceInfo() async {
    return DeviceInfoResult(
      deviceName: 'Linux PC',
      deviceModel: 'Desktop',
      osVersion: 'Linux',
      platform: 'linux',
      isPhysicalDevice: true,
    );
  }
}

class WebPlatformAdapter implements PlatformAdapter {
  @override
  bool get isDesktop => false;
  @override
  bool get isMobile => false;
  @override
  bool get isAndroid => false;
  @override
  bool get isIOS => false;
  @override
  bool get isHarmonyOS => false;
  @override
  bool get isWindows => false;
  @override
  bool get isMacOS => false;
  @override
  bool get isLinux => false;
  @override
  bool get isWeb => true;

  @override
  Future<void> initialize() async {}

  @override
  Future<String> getAppDataDirectory() async {
    return '/web_data';
  }

  @override
  Future<String> getSecureStorageDirectory() async {
    return '/web_secure';
  }

  @override
  Future<void> setWindowSize(double width, double height) async {}

  @override
  Future<void> setWindowTitle(String title) async {
    // Web title handled by browser
  }

  @override
  Future<void> minimizeWindow() async {}

  @override
  Future<void> maximizeWindow() async {}

  @override
  Future<void> closeWindow() async {}

  @override
  Future<DeviceInfoResult> getDeviceInfo() async {
    return DeviceInfoResult(
      deviceName: 'Web Browser',
      deviceModel: 'Web',
      osVersion: 'Web',
      platform: 'web',
      isPhysicalDevice: false,
    );
  }
}

class PlatformAdapterFactory {
  static PlatformAdapter create() {
    if (kIsWeb) {
      return WebPlatformAdapter();
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return AndroidPlatformAdapter();
      case TargetPlatform.iOS:
        return IOSPlatformAdapter();
      case TargetPlatform.windows:
        return WindowsPlatformAdapter();
      case TargetPlatform.macOS:
        return MacOSPlatformAdapter();
      case TargetPlatform.linux:
        return LinuxPlatformAdapter();
      default:
        return AndroidPlatformAdapter();
    }
  }
}
