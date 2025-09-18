import 'dart:ui';

import 'package:current_app_detector/current_app_detector.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';


import 'package:flutter/material.dart';

class OverlayWidget extends StatelessWidget {
  final Map<String, double> timeData = {"time": 0.5};

  void _openAppDetails() {
    // This would typically use package_info_plus or similar to open app details
    print("Opening app details for com.rishiwar.keybg");
    // Example: AppSettings.openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Center(
      child: Container(
        height: screenHeight * 0.6, // 70% of screen height
        width: MediaQuery.of(context).size.width * 0.85,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
          Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              Column(
                mainAxisAlignment:MainAxisAlignment.center ,
                children: [
                  // Lottie animation instead of icon
                  Icon(Icons.dangerous_rounded, size: 64,color: Colors.red,),
                  const SizedBox(height: 16),
                  Text(
                    "App Restricted",
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.blue[800],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ],
          ),
        ),
            SizedBox(height: 20,),
            Expanded(
              child: Material(
                type: MaterialType.transparency,
                child: Container(

                  child: SingleChildScrollView(
                    child: _buildDescription(),
                  ),
                ),
              ),
            ),
            SizedBox(height: 10,),
            _buildActionButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Column(
      children: [
        Text(
          "EMI Payment Restriction",

          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Text(
            "This action has been temporarily restricted due to an active Equated Monthly Installment (EMI) arrangement on your account. During the EMI period, certain account modifications are limited to ensure payment continuity and protect both your financial interests and our service sustainability.",
            style: GoogleFonts.openSans(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,

            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "Why is this restriction in place?",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Text(
            "EMI arrangements require consistent payment schedules. Allowing account modifications during this period could disrupt payment processing, potentially leading to service interruptions or additional fees. This restriction helps ensure that your EMI payments continue uninterrupted until the arrangement is fully completed.",
            style: GoogleFonts.openSans(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "When will this restriction be lifted?",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Text(
            "This restriction will be automatically lifted once your EMI arrangement is fully paid and completed. You will receive a notification confirming when all restrictions have been removed and full account access has been restored.",
            style: GoogleFonts.openSans(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "Need assistance?",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Text(
            "If you have questions about your EMI arrangement or believe this restriction has been applied in error, please contact our support team through the app details section.",
            style: GoogleFonts.openSans(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: ElevatedButton.icon(
        onPressed: (){CurrentAppDetector.goHome();},
        icon: const Icon(Icons.exit_to_app,color: Colors.white, size: 24),
        label: Text(
          "Go Back",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[700],
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 4,
        ),
      ),
    );
  }
}



class OverlayWidget2 extends StatelessWidget {
  final Map<String, double> timeData = {"time": 0.5};

  void _openAppDetails() {
    // This would typically use package_info_plus or similar to open app details
    print("Opening app details for com.rishiwar.keybg");
    // Example: AppSettings.openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Center(
      child: Container(
        height: screenHeight * 0.6, // 70% of screen height
        width: MediaQuery.of(context).size.width * 0.85,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  Column(
                    mainAxisAlignment:MainAxisAlignment.center ,
                    children: [
                      // Lottie animation instead of icon
                      Icon(Icons.dangerous_rounded, size: 64,color: Colors.red,),
                      const SizedBox(height: 16),
                      Text(
                        "Device Restricted",
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.blue[800],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Material(
                type: MaterialType.transparency,
                child: Container(

                  child: SingleChildScrollView(
                    child: _buildDescription(),
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Column(
      children: [
        Text(
          "EMI Payment Restriction",

          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Text(
            "This action has been temporarily restricted due to an active Equated Monthly Installment (EMI) arrangement on your account. During the EMI period, certain account modifications are limited to ensure payment continuity and protect both your financial interests and our service sustainability.",
            style: GoogleFonts.openSans(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,

            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "Why is this restriction in place?",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Text(
            "EMI arrangements require consistent payment schedules. Allowing account modifications during this period could disrupt payment processing, potentially leading to service interruptions or additional fees. This restriction helps ensure that your EMI payments continue uninterrupted until the arrangement is fully completed.",
            style: GoogleFonts.openSans(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "When will this restriction be lifted?",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Text(
            "This restriction will be automatically lifted once your EMI arrangement is fully paid and completed. You will receive a notification confirming when all restrictions have been removed and full account access has been restored.",
            style: GoogleFonts.openSans(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "Need assistance?",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Text(
            "If you have questions about your EMI arrangement or believe this restriction has been applied in error, please contact our support team through the app details section.",
            style: GoogleFonts.openSans(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }


}