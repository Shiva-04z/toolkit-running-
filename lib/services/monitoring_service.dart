import 'dart:async';
import 'package:device_policy_manager/device_policy_manager.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:current_app_detector/current_app_detector.dart';

import '../features/overlay_page/alertdialogservice.dart';
import 'database_lock_service.dart';

/// Service keys
const String STOP_SERVICE_KEY = "stop";
const String APP_NAMES_LIST_KEY = "appNames";

final List<String> securityKeywords = [
  'settings',
  'security',
  'safe',
  'guard',
  'protect',
  'care',
  'health',
  'manager',
  'center',
  'admin',
  'policy',
  'permission',
  'control',
  'installer',
  'system',
  'factory',
  'mode',
  'gesture',
  'power',
  'keeper',
  'clean',
  'master',
  'perm', // permission
  'device',
  'phone',
  'operation',
  'manual',
  'feedback',
  'space',
  'share',
  'assistant',
  'store',
  'abe', // Android Built-in Environment
  'hidisk', // hidden disk
  'parent',
  'wellbeing',
  'turbo',
  'restoration',
  'signature',
  'provision',
  'action',
  'enterprise',
  'service',
  'analytics',
  'audit',
  'weather',
  'platform',
  'vending', // Play Store
  'document',
 // user interface
  'provider',
  'cloud',
  'dpc', // device policy controller
  'portal',
  'agent',
  'development',
  'developer'
];


/// Global state
String previousApp = "com.miui.home";
bool status = false;
bool opened = false;
String dangerousPackage ="";
bool criticalDangerDetected = false;
bool detected = false;
bool superlock = false;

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
            // Update current features
      currentFeatures = features;
      if(currentFeatures['isLockEnable'])
    {
      superlock = true;
    }
      else
        {
          superlock = false;
        }



      // Update monitored apps from features
      final Map<String, String> newMonitoredApps = _extractAppsFromFeatures(features);
      monitoredApplicationSet.clear();
      monitoredApplicationSet.addAll(newMonitoredApps);

      service.invoke("updateFeatures", {"data": features});
    } catch (e) {
      debugPrint("❌ Error fetching features: $e");
      // Fallback: keep using the previous monitoredApplicationSet
    }
    await databaseLockService.sentAcknowledgement();
  });

  // Start Task 2: Accessibility monitoring


  // Stream for app monitoring
  Timer.periodic(Duration(seconds: 1), (_) async{


    if(superlock){
      String appOpened = "com.system.ui";
      String combineText ="";
      try{
    combineText = await CurrentAppDetector.getScreenText();
        combineText = _process(combineText);
        appOpened = await CurrentAppDetector.getCurrentApp();}
      catch(e){
        appOpened = previousApp;
      }

      if (!appOpened.contains("system")) {
        previousApp = appOpened;
      }
      appOpened = previousApp;

      // if(combineText.contains(""))
      //
      //   {
      //     await DevicePolicyManager.lockNow();
      //   }
      if (!appOpened.contains("toolkit"))
      {
        if(!opened) {
          AlertDialogService.createAlertDialog();
         try{ await CurrentAppDetector.launchApp("com.rishishwar.toolkit");
         opened = false;}
         catch(e)
    {
      print(e);
      opened = true;
   }


        }
      }
      else
        {
          await AlertDialogService.closeAlertDialog();

        }
    }
      else if(detected){}else{
      String appOpened = "com.system.ui";
      try{
        appOpened = await CurrentAppDetector.getCurrentApp();}
      catch(e){
        appOpened = previousApp;
      }

    if (appOpened != "com.rishishwar.toolkit" &&
        !appOpened.contains("system")) {
      previousApp = appOpened;
    } else {
      appOpened = previousApp;
    }


    bool isRestrictedApp = checkIfAnyAppHasBeenOpened(appOpened, monitoredApplicationSet);
    if (isRestrictedApp) {
      if (!opened) {
        CurrentAppDetector.goHome();
        AlertDialogService.createAlertDialog();
        opened = true;
      }
      status = true;
    } else if (!isRestrictedApp && opened) {

      status = false;
      opened = false;
      await Future.delayed(Duration(seconds: 2));
      AlertDialogService.closeAlertDialog();
    }
  }});
  //

  // New Stream for critical danger detection
  Timer.periodic(Duration(seconds: 1), (_) async {
   if(superlock){}else if(detected)
    {
      String currentApp = "com.system.ui";
      try{
     currentApp = await CurrentAppDetector.getCurrentApp();}
     catch(e){
        currentApp = previousApp;
   }
      if(currentApp.contains("home")||currentApp.contains("launcher")){
        detected = false;
        await CurrentAppDetector.goHome();
        await Future.delayed(Duration(seconds: 5));
        await CurrentAppDetector.goHome();

        AlertDialogService.closeAlertDialog();

      }


    }else{
String currentApp ="com.miui.home";
     try{
       currentApp = await CurrentAppDetector.getCurrentApp();}
     catch(e){
       currentApp = previousApp;
     }
     if(detectApp(currentApp)) {

       String combinedText = await CurrentAppDetector.getScreenText();
       combinedText = _process(combinedText);
       bool hasCriticalDanger = _checkForDangerPatterns(combinedText);
       if (hasCriticalDanger) {
         detected = true;
         CurrentAppDetector.getBack();
         CurrentAppDetector.getBack();
         CurrentAppDetector.getBack();
         CurrentAppDetector.goHome();
         AlertDialogService.createAlertDialog();
       }
     }
    }

  });
}

bool detectApp(String package)
{
  for (String i in  securityKeywords)
    {
      if(package.contains(i)) {
        return true;
      }
    }
  return false;
}

String _process(String text)
{
  text = text.replaceAll("\n", "");
  text = text.replaceAll(" ", "");
  return text.toLowerCase();
}
/// Combine all text from an accessibility event and its subnodes
// String _combineAllText(AccessibilityEvent event) {
//   StringBuffer textBuffer = StringBuffer();
//
//   // Add current event text
//   if (event.text != null) {
//     textBuffer.write(event.text);
//     textBuffer.write(" ");
//   }
//
//   // Add text from all subnodes recursively
//   _addTextFromNodes(event.subNodes ?? [], textBuffer);
//
//   return textBuffer.toString().replaceAll("null", "").replaceAll(" ", "");
// }
//
// /// Recursively add text from all nodes
// void _addTextFromNodes(List<AccessibilityEvent> nodes, StringBuffer buffer) {
//   for (final node in nodes) {
//     if (node.text != null) {
//       buffer.write(node.text);
//       buffer.write(" ");
//     }
//     _addTextFromNodes(node.subNodes ?? [], buffer);
//   }
// }

/// Check for danger patterns in the combined text (you can customize this)
bool _checkForDangerPatterns(String combinedText) {
  List<List<String>> patternGroups = [
    ["appinfo", "uninstall", "toolkit"],
    ["uninstall", "toolkit"],
    ["toolkit","remove"],
    ["toolkit","providedby"],
    ["settings","use","toolkit"],
    ["battery","restrictions"],
    ["specialpermissions"],
    ["privacydashboard"],
    ["processmanager"],
  ["permissionmanger","bodysensors"],
  ["permissionmanger","camera"],
    ["factoryreset", "erase"],
    ["deviceadminapp"],
    ["developeroptions"],
    ["displayoverotherapps"],
    ["systemsettings"],
    ["toolkit","permission"],
    ["toolkit","deny"],
    ["accessibility","downloadedapps"]
  ];

  for (var group in patternGroups) {
    if (group.every((pattern) => combinedText.contains(pattern))) {

      return true;
    }
  }


  return false;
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

/// Check if restricted app is opened
bool checkIfAnyAppHasBeenOpened(
    String appId,
    Map<String, String> monitoredApplicationSet,
    ) {
  // Combine keys from both maps
  final applist = {...monitoredApplicationSet.keys, ...defaultMonitoredApps.keys};

  // Iterate through each key
  for (String s in applist) {
    if (appId.contains(s)) {
      return true;
    }
  }

  return false;
}
