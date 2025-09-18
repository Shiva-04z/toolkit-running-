import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_accessibility_service/flutter_accessibility_service.dart';
import 'package:flutter_accessibility_service/accessibility_event.dart';
import 'package:current_app_detector/current_app_detector.dart';

import '../features/overlay_page/alertdialogservice.dart';
import 'database_lock_service.dart';

/// Service keys
const String STOP_SERVICE_KEY = "stop";
const String APP_NAMES_LIST_KEY = "appNames";

/// Global state
String previousApp = "com.miui.home";
bool status = false;
bool opened = false;

/// Default restricted apps
const Map<String, String> defaultMonitoredApps = {
  "com.android.danger": "Danger"
};

/// Entry point for the unified service
@pragma('vm:entry-point')
Future<void> onUnifiedServiceStart(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init DB service
  final DatabaseLockService databaseLockService = await DatabaseLockService.init();

  // Register stop listener
  _registerListener(service);

  // Keep state for monitored apps and features
  Map<String, String> monitoredApplicationSet = {};
  Map<String, dynamic> currentFeatures = {};

  // Start Task 1: Periodic DB fetch every 10s
  Timer.periodic(const Duration(seconds: 10), (_) async {
    try {
      final features = await databaseLockService.getAllFeatures();
      debugPrint("✅ Features fetched at ${DateTime.now()}: $features");

      // Update current features
      currentFeatures = features;

      // Update monitored apps from features
      final Map<String, String> newMonitoredApps = _extractAppsFromFeatures(features);
      monitoredApplicationSet.clear();
      monitoredApplicationSet.addAll(newMonitoredApps);

      service.invoke("updateFeatures", {"data": features});
    } catch (e) {
      debugPrint("❌ Error fetching features: $e");
      // Fallback: keep using the previous monitoredApplicationSet
    }
  });

  // Start Task 2: Accessibility monitoring
  bool enabled = await FlutterAccessibilityService.isAccessibilityPermissionEnabled();
  if (!enabled) {
    await FlutterAccessibilityService.requestAccessibilityPermission();
  }

  FlutterAccessibilityService.accessStream.listen((event) async {
    String appOpened = event.packageName ?? "com.android.systemui";
    Map<String, String> previousApplicationSet = Map.from(monitoredApplicationSet);

    // bool found = _checkForDangerousNode(event);
    // if (found) {
    //   appOpened = "com.android.danger";
    // }

    if (appOpened != "com.rishishwar.toolkit" &&
        !appOpened.contains("system")) {
      previousApp = appOpened;
    } else {
      appOpened = previousApp;
    }

    debugPrint("📱 Current App: $appOpened");

    bool isRestrictedApp = checkIfAnyAppHasBeenOpened(appOpened, monitoredApplicationSet);
    if (isRestrictedApp) {
      if (!opened) {
        CurrentAppDetector.goHome();
        AlertDialogService.createAlertDialog();
        opened = true;
      }
      status = true;
    } else {
      AlertDialogService.closeAlertDialog();
      status = false;
      opened = false;
    }
  });


}

/// Extract apps from features data
Map<String, String> _extractAppsFromFeatures(Map<String, dynamic> features) {
  final Map<String, String> appsMap = {};

  try {
    final appsList = features['apps'] as List<dynamic>?;
    if (appsList != null) {
      for (final app in appsList) {
        final appString = app.toString();
        appsMap[appString] = appString;
      }
    }
  } catch (e) {
    debugPrint("❌ Error extracting apps from features: $e");
  }

  return appsMap;
}

/// Register stop listener
void _registerListener(ServiceInstance service) {
  service.on(STOP_SERVICE_KEY).listen((event) {
    service.stopSelf();
  });
}

/// Check nodes for dangerous strings
bool _checkForDangerousNode(AccessibilityEvent event) {
  if ((event.text ?? "").toLowerCase().contains("manage apps")) {
    return true;
  }
  return _traverseNodes(event.subNodes ?? []);
}

bool _traverseNodes(List<AccessibilityEvent> nodes) {
  for (final node in nodes) {
    if ((node.text ?? "").toLowerCase().contains("manage apps")) {
      return true;
    }
    if (_traverseNodes(node.subNodes ?? [])) return true;
  }
  return false;
}

/// Check if restricted app is opened
bool checkIfAnyAppHasBeenOpened(
    String appId,
    Map<String, String> monitoredApplicationSet,
    ) {
  if ({...monitoredApplicationSet.keys, ...defaultMonitoredApps.keys}
      .contains(appId)) {
    return true;
  }
  return false;
}