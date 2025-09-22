import 'dart:ui';

import 'package:flutter_background_service/flutter_background_service.dart';

import 'monitoring_service.dart';

Future<void> startMonitoringService() async {
  final monitoringService = FlutterBackgroundService();
  IosConfiguration iosConfiguration = IosConfiguration();


  // Monitoring Service should have an OnBoot Broadcast Receiver Attached as well
  // It would also popup a notification signifying its running status
  DartPluginRegistrant.ensureInitialized();
  AndroidConfiguration androidConfiguration = AndroidConfiguration(
    onStart: onUnifiedServiceStart,
    autoStart: true,
    isForegroundMode: true,
    autoStartOnBoot: true,

    initialNotificationTitle: "EMI Service",
    initialNotificationContent: "Monitoring App Service",

  );

  await monitoringService.configure(
      iosConfiguration: iosConfiguration,
      androidConfiguration: androidConfiguration
  );

  monitoringService.startService();
}


