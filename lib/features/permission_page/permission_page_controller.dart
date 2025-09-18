import 'dart:convert';
import 'dart:ui';

import 'package:current_app_detector/current_app_detector.dart';
import 'package:device_policy_manager/device_policy_manager.dart';
import 'package:disable_battery_optimization/disable_battery_optimization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_accessibility_service/flutter_accessibility_service.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/flutter_background_service.dart';

class PermissionPageController extends GetxController {
  RxBool isAccessibilityGranted = false.obs;
  RxBool isAdminGranted = false.obs;
  RxBool isOverlayGranted = false.obs;
  RxBool isBatteryGranted = false.obs;
  RxBool isNotificationGranted = false.obs;
  RxBool isUsageGranted = false.obs;
  RxBool isCameraGranted = false.obs;
  RxBool isLocationGranted = false.obs;
  RxBool isEnrolled = false.obs;
  RxBool isPrivacyAccepted = false.obs;
  RxBool finalStatus = false.obs;
  RxString userId = "".obs;

  Future<bool> checkForPermission(String title) async {
    switch (title) {
      case "Policy":
        {
          try{
            SharedPreferences prefs =await SharedPreferences.getInstance();
            final bool isPermission = prefs.getBool("privacyAccepted") ?? false;
            return isPermission;
          }
          catch(e)
        {
          return false;
        }
        }
      case "Accessibility":
        {
          try {
            final bool isPermission =
                await FlutterAccessibilityService.isAccessibilityPermissionEnabled();
            return isPermission;
          } catch (e) {
            return false;
          }
        }
      case "Enroll":
        {
          try {
            SharedPreferences prefs = await SharedPreferences.getInstance();
            bool isPermission = prefs.getString("userId")?.isNotEmpty ?? false;
            return isPermission;
          } catch (e) {
            return false;
          }
        }
      case "Notifications":
        {
          try {
            final bool isPermission = await Permission.notification.isGranted;
            print("On Notification Node");
            return isPermission;
          } catch (e) {
            return false;
          }
        }
      case "Battery":
        {
          try {
            final bool isPermission =
                await DisableBatteryOptimization
                    .isBatteryOptimizationDisabled ??
                false;
            return isPermission;
          } catch (e) {
            return false;
          }
        }

      case "Device Admin":
        {
          try {
            final bool isPermission =
                await DevicePolicyManager.isPermissionGranted();
            return isPermission;
          } catch (e) {
            return false;
          }
        }
      case "Usage Stats":
        {
          try {
            final bool isPermission =
                await CurrentAppDetector.checkUsagePermission();
            return isPermission;
          } catch (e) {
            return false;
          }
        }
      case "Overlay":
        {
          try {
            final bool isPermission =
                await Permission.systemAlertWindow.isGranted;
            return isPermission;
          } catch (e) {
            return false;
          }
        }
      case "Camera":
        {
          try {
            final bool isPermission = await Permission.camera.isGranted;
            return isPermission;
          } catch (e) {
            return false;
          }
        } case "Location":
        {
          try {
            final bool isPermission = await Permission.locationAlways.isGranted;
            return isPermission;
          } catch (e) {
            return false;
          }
        }
      default:
        {
          return false;
        }
    }
  }


  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    checkForPermissions();
  }


  Future<void> checkForPermissions()
  async {
    isAccessibilityGranted.value = await checkForPermission("Accessibility");
    isAdminGranted.value = await checkForPermission("Device Admin");
    isCameraGranted.value = await checkForPermission("Camera");
    isLocationGranted.value = await checkForPermission("Location");
    isBatteryGranted.value = await checkForPermission("Battery");
    isUsageGranted.value = await checkForPermission("Usage Stats");
    isEnrolled.value = await checkForPermission("Enroll");
    isOverlayGranted.value = await checkForPermission("Overlay");
    isNotificationGranted.value = await checkForPermission("Notifications");
    isPrivacyAccepted.value = await checkForPermission("Policy");
    checkFinalStatus();
  }


   checkFinalStatus()
  async {
    finalStatus.value =  isAccessibilityGranted.value &&
    isAdminGranted.value &&
    isCameraGranted.value &&
    isLocationGranted.value &&
    isBatteryGranted.value &&
    isUsageGranted.value &&
    isEnrolled.value &&
    isOverlayGranted.value &&
    isNotificationGranted.value &&
    isPrivacyAccepted.value ;

    if(finalStatus.value==true)
      {
        await startService();

        Get.snackbar("Service Running", "Automatically closing App",backgroundColor: Colors.green.shade700, colorText: Colors.white,duration: Duration(seconds: 2),snackStyle: SnackStyle.FLOATING);
        await Future.delayed(Duration(seconds: 2));
        CurrentAppDetector.goHome();
      }
    else
      {
      }
  }


  startService() async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    SharedPreferences preferences = await SharedPreferences.getInstance();
    print("Here goes Nothing ${preferences.getString("userId")}");
    await startMonitoringService();

  }





  Future<void> askPermission(String title) async {
    switch (title) {
      case "Accessibility":
        {
          try {
            isAccessibilityGranted.value = await checkForPermission(title);
            if (!isAccessibilityGranted.value) {
              await FlutterAccessibilityService.requestAccessibilityPermission();
            }
            isAccessibilityGranted.value = await checkForPermission(title);
            checkFinalStatus();
          } catch (e) {
            print(e);
          }

          break;
        }
      case "Device Admin":
        {
          try {
            isAdminGranted.value = await checkForPermission(title);
            if (!isAdminGranted.value) {
              await DevicePolicyManager.requestPermession();
            }
            isAdminGranted.value = await checkForPermission(title);
            checkFinalStatus();
          } catch (e) {
            print(e);
          }

          break;
        }
      case "Usage Stats":
        {
          try {
            isUsageGranted.value = await checkForPermission(title);
            if (!isUsageGranted.value) {
              await CurrentAppDetector.getUsagePermission();
            }
            isUsageGranted.value = await checkForPermission(title);
            checkFinalStatus();
          } catch (e) {
            print(e);
          }

          break;
        }
      case "Overlay":
        {
          try {
            isOverlayGranted.value = await checkForPermission(title);
            if (!isOverlayGranted.value) {
              await Permission.systemAlertWindow.request();
            }
            isOverlayGranted.value = await checkForPermission(title);
            checkFinalStatus();
          } catch (e) {
            print(e);
          }
          break;
        }
      case "Battery":
        {
          try {
            isBatteryGranted.value = await checkForPermission(title);
            if (!isBatteryGranted.value) {
              await DisableBatteryOptimization.showDisableBatteryOptimizationSettings();
            }
            isBatteryGranted.value = await checkForPermission(title);
            checkFinalStatus();
          } catch (e) {
            print(e);
          }
          break;
        }
      case "Notifications":
        {
          try {
            isNotificationGranted.value = await checkForPermission(title);
            if (!isNotificationGranted.value) {
              await Permission.notification.request();
            }
            isNotificationGranted.value = await checkForPermission(title);
            checkFinalStatus();
          } catch (e) {
            print(e);
          }
          break;
        }
      case "Enroll":
        {
          try {
            isEnrolled.value = await checkForPermission(title);
            if (!isEnrolled.value) {
              await registerDevice();
            }
            isEnrolled.value = await checkForPermission(title);
            checkFinalStatus();
          } catch (e) {
            print(e);
          }
          break;
        }
      case "Policy":
        {
          try {
            isPrivacyAccepted.value = await checkForPermission(title);
            if (!isPrivacyAccepted.value) {
              await askForPrivacy();
            }
            isPrivacyAccepted.value = await checkForPermission(title);
            checkFinalStatus();
          } catch (e) {
            print(e);
          }
        }
      case "Location":
        {
          try {
            isLocationGranted.value = await checkForPermission(title);
            if (!isLocationGranted.value) {
              await Permission.location.request();await Permission.locationAlways.request();
            }
            isLocationGranted.value = await checkForPermission(title);
            checkFinalStatus();
          } catch (e) {
            print(e);
          }
          break;
        }
      case "Camera":
        try {
          isCameraGranted.value = await checkForPermission(title);
          if (!isCameraGranted.value) {
            await Permission.camera.request();
          }
          isCameraGranted.value = await checkForPermission(title);
          checkFinalStatus();
        } catch (e) {
          print(e);
        }
    }
  }

  Future<void> checkCameraPermission() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) openAppSettings();
  }



  Future<void> registerDevice() async {
    await checkCameraPermission();
    var isScanned = false;

    Get.defaultDialog(
      title: "Register Device",
      content: SizedBox(
        height: 300,
        width: 300,
        child: Column(
          children: [
            const Text("Scan the QR Displayed"),
            const SizedBox(height: 10),
            Expanded(
              child: MobileScanner(
                controller: MobileScannerController(
                  facing: CameraFacing.back,
                  torchEnabled: false,
                ),
                onDetect: (capture) async {
                  if (isScanned) return;
                  final barcode = capture.barcodes.first;
                  final rawValue = barcode.rawValue;

                  if (rawValue != null) {
                    try {
                      final data = jsonDecode(rawValue);
                      if (data is Map<String, dynamic>) {
                        isScanned = true;
                        print("✅ Scanned JSON: $data");

                        if (data['userId'] != null) {
                          SharedPreferences prefs =
                              await SharedPreferences.getInstance();
                          prefs.setString("userId", data['userId']);
                          userId.value = data['userId'];
                          Get.back();
                          Get.snackbar(
                            "Sucess",
                            "The Device is ready",
                            colorText: Colors.white,
                            backgroundColor: Colors.green,
                          );
                        } else {
                          Get.back();
                          Get.snackbar(
                            "Error",
                            "Invalid QR",
                            colorText: Colors.white,
                            backgroundColor: Colors.red,
                          );
                        }
                      }
                    } catch (e) {
                      print("❌ Error parsing JSON: $e");
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }






  Future<void> _onAcceptPressed() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('privacyAccepted', true);
    isPrivacyAccepted.value = true;
    Get.back();
     }


Future<void> askForPrivacy() async {


    // 2. Reactive variable to track the state of the acceptance checkbox
    final RxBool isCheckboxChecked = false.obs;

    // 3. Build and show the dialog
    await Get.dialog(
      WillPopScope(
        // Prevent closing the dialog by pressing the back button
        onWillPop: () async => false,
        child: AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          contentPadding: const EdgeInsets.all(0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: SingleChildScrollView(
            child: Container(
              width: double.maxFinite,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header - Using a prominent serif font for the title
                  Text(
                    'Privacy Policy & Terms of Use',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.blueGrey.shade800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Policy Content
                  _PolicyTextContent(),

                  const SizedBox(height: 20),

                  // Checkbox for Acceptance
                  Obx(
                        () => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: isCheckboxChecked.value,
                          onChanged: (bool? newValue) {
                            isCheckboxChecked.value = newValue ?? false;
                          },
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'I have read, understood, and accept the Privacy Policy & Terms of Use.',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Accept Button
                  Obx(
                        () => SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isCheckboxChecked.value ? _onAcceptPressed : null,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.deepPurpleAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'ACCEPT & CONTINUE',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  // Nested function to handle the button press logi
}






class _PolicyTextContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Introductory text
        Text(
          'To provide our full range of services, this application requires specific permissions. We are committed to transparency and protecting your data.',
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 1.5,
            color: Colors.grey.shade700,
          ),
          textAlign: TextAlign.justify,
        ),
        const SizedBox(height: 16),

        // Permissions Section Header
        Text(
          'Required Permissions:',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.blueGrey.shade800,
          ),
        ),
        const SizedBox(height: 8),

        // Permissions List
        Text(
          '• Accessibility: Enhances app usability and enables core functionality.\n'
              '• Device Administrator: Enforces critical security policies on the device.\n'
              '• Usage Statistics: Monitors app performance to optimize your experience.\n'
              '• Display Over Others: Allows important system alerts and notifications to be shown.\n'
              '• Battery Optimization: Ensures essential background services run reliably.\n'
              '• Notifications: Delivers important alerts and reminders directly to you.\n'
              '• Camera: Used exclusively for scanning QR codes during the initial device registration process.\n'
              '• Location (Always): Required for continuous location-based features, even when the app is not active.\n'
              '• Device Enrollment: Securely links this device to your unique account.\n',
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 1.4,
            color: Colors.grey.shade800,
          ),
          textAlign: TextAlign.left,
        ),
        const SizedBox(height: 16),

        // Fair Usage Policy Header
        Text(
          'Our Fair Usage Policy:',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.blueGrey.shade800,
          ),
        ),
        const SizedBox(height: 8),

        // Fair Usage Policy List
        Text(
          '• All permissions are requested solely for app functionality and your security.\n'
              '• We do not sell or share your personal data with third parties without your explicit consent.\n'
              '• You retain full control and can revoke any permission at any time through your device settings.\n'
              '• Location and background data are used exclusively for providing app services.\n'
              '• Any misuse of the application, including tampering or unauthorized distribution, is strictly prohibited.\n'
              '• By accepting, you agree to use this application responsibly and in accordance with these terms.\n',
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 1.4,
            color: Colors.grey.shade800,
          ),
          textAlign: TextAlign.left,
        ),
      ],
    );
  }
}