import 'package:current_app_detector/current_app_detector.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:toolkit/features/home_page/home_page_binidings.dart';
import 'package:toolkit/features/home_page/home_page_view.dart';
import 'package:toolkit/features/permission_page/permission_page_controller.dart';
import 'package:iconsax/iconsax.dart';

class PermissionPageView extends GetView<PermissionPageController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 2,
      shadowColor: Colors.deepPurple.withOpacity(0.1),
      title: Text(
        "Key Installer",
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w700,
          fontSize: 24,
          color: Colors.deepPurple.shade800,
        ),
      ),
      centerTitle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(16),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        // Header Section
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.deepPurple.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                Icons.security_rounded,
                size: 48,
                color: Colors.deepPurple.shade700,
              ),
              const SizedBox(height: 12),
              Text(
                "Permissions Required",
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.deepPurple.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "We need the following permissions to function properly. "
                    "Once all permissions are granted, close and restart the app to start the service.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        // Permissions Grid
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // Row 1
                _buildPermissionRow([
                  _buildPermissionCard(
                    Icons.privacy_tip_rounded,
                    "Policy",
                    controller.isPrivacyAccepted,
                  ),
                  _buildPermissionCard(
                    Icons.notifications_active_rounded,
                    "Notifications",
                    controller.isNotificationGranted,
                  ),
                ]),

                // Row 2
                _buildPermissionRow([
                  _buildPermissionCard(
                    Icons.accessibility_rounded,
                    "Accessibility",
                    controller.isAccessibilityGranted,
                  ),
                  _buildPermissionCard(
                    Icons.admin_panel_settings_rounded,
                    "Device Admin",
                    controller.isAdminGranted,
                  ),
                ]),

                // Row 3
                _buildPermissionRow([
                  _buildPermissionCard(
                    Icons.analytics_rounded,
                    "Usage Stats",
                    controller.isUsageGranted,
                  ),
                  _buildPermissionCard(
                    Icons.layers_rounded,
                    "Overlay",
                    controller.isOverlayGranted,
                  ),
                ]),

                // Row 4
                _buildPermissionRow([
                  _buildPermissionCard(
                    Icons.camera_alt_rounded,
                    "Camera",
                    controller.isCameraGranted,
                  ),
                  _buildPermissionCard(
                    Icons.location_on_rounded,
                    "Location",
                    controller.isLocationGranted,
                  ),
                ]),

                // Row 5
                _buildPermissionRow([
                  _buildPermissionCard(
                    Icons.battery_full_rounded,
                    "Battery",
                    controller.isBatteryGranted,
                  ),
                  _buildPermissionCard(
                    Icons.qr_code_scanner_rounded,
                    "Enroll",
                    controller.isEnrolled,
                  ),
                ]),

                const SizedBox(height: 24),

                // Continue Button
                Obx(() => controller.finalStatus.value
                    ? Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: SizedBox(
                    height: 56,
                    width: 200,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple.shade700,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                      ),
                      onPressed: () {
                        Get.to(HomePageView(),binding: HomePageBindings());
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Continue",
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),
                )
                    : const SizedBox(height: 20)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionRow(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: children
            .map((child) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: child,
          ),
        ))
            .toList(),
      ),
    );
  }

  Widget _buildPermissionCard(IconData icon, String title, RxBool isGranted) {
    return Obx(() {
      final bool granted = isGranted.value;
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: granted ? Colors.green.shade100 : Colors.grey.shade200,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon with status badge
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: granted
                          ? Colors.green.shade50
                          : Colors.deepPurple.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 32,
                      color: granted
                          ? Colors.green.shade700
                          : Colors.deepPurple.shade700,
                    ),
                  ),
                  if (granted)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // Title
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: granted
                      ? Colors.green.shade700
                      : Colors.grey.shade700,
                ),
              ),

              const SizedBox(height: 12),

              // Grant Button
              SizedBox(
                width: 100,
                height: 36,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: granted
                        ? Colors.green.shade600
                        : Colors.deepPurple.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: granted
                      ? null
                      : () {
                    controller.askPermission(title);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        granted ? Icons.check_rounded : Icons.lock_open_rounded,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        granted ? "Granted" : "Grant",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}