import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class DatabaseLockService {
  late final String userId;
  late final String _baseUrl;


  final StreamController<List<String>> _featureController =
  StreamController<List<String>>.broadcast();

  Stream<List<String>> get featuresStream => _featureController.stream;

  /// Private constructor
  DatabaseLockService._(this.userId) {
    _baseUrl =
    "https://keygenration-default-rtdb.firebaseio.com/users/$userId/features.json";
  }

  /// Public constructor (looks like DatabaseService())
  factory DatabaseLockService() {
    throw Exception(
        "❌ Use DatabaseService.init() instead of DatabaseService() directly.");
  }

  /// Use this to actually create it
  static Future<DatabaseLockService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('userId') ?? "";
    return DatabaseLockService._(id);
  }

  /// One-time fetch
  Future <Map<String,dynamic>> getAllFeatures() async {
    final response = await http.get(Uri.parse(_baseUrl));
    Map<String,dynamic> data  = {};
    if (response.statusCode == 200) {
      data = jsonDecode(response.body);
     }
    return data;
  }

  Future<String> _getAddressFromLocation() async {
    String address = "";

    // Check location permissions
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return address;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return address;
    }

    // Rest of your existing code...
    if (!await Geolocator.isLocationServiceEnabled()) {
      return address;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 10));

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 10));

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        address = [
          place.name,
          place.street,
          place.subThoroughfare,
          place.thoroughfare,
          place.subLocality,
          place.locality,
          place.subAdministrativeArea,
          place.administrativeArea,
          place.postalCode,
          place.country,
        ].where((e) => e != null && e.toString().trim().isNotEmpty).join(", ");
      }
    } catch (e) {
      debugPrint("Error getting location: $e");
    }

    return address;
  }


  Future<void> sentAcknowledgement() async {
    try {
      final now = DateTime.now();
      final formattedDate =
          "Updated on ${now.day.toString().padLeft(2, '0')}/"
          "${now.month.toString().padLeft(2, '0')}/"
          "${now.year}, ${now.hour.toString().padLeft(2, '0')}:"
          "${now.minute.toString().padLeft(2, '0')}";

      String placemark = await _getAddressFromLocation();
      Map<String, dynamic> body = {
        "Apps Version": formattedDate,
      };

      if (placemark.isNotEmpty) {
        body["Address"] = placemark;
      }

      final String apiString = "https://keygenration-default-rtdb.firebaseio.com/users/$userId/.json";
      debugPrint("Sending to: $apiString");
      debugPrint("Body: $body");

      final response = await http.patch(
        Uri.parse(apiString),
        body: json.encode(body), // Make sure to encode the body as JSON
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        debugPrint("Acknowledgement sent successfully");
      } else {
        debugPrint("Failed to send acknowledgement. Status code: ${response.statusCode}");
        debugPrint("Response: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error in sentAcknowledgement: $e");
    }
  }
  /// Start listening for live updates
  Future<void> listenForChanges() async {
    final request =
    http.Request("GET", Uri.parse("$_baseUrl?ns=keygenration-default-rtdb"))
      ..headers["Accept"] = "text/event-stream";

    final client = http.Client();
    final response = await client.send(request);

    response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
      if (line.startsWith("data: ")) {
        final jsonStr = line.substring(6).trim();
        if (jsonStr == "null") return;

        try {
          final data = jsonDecode(jsonStr);
          if (data is List) {
            print(data);
          }
        } catch (e) {
          debugPrint("⚠️ Error parsing RTDB stream: $e");
        }
      }
    });
  }

  void dispose() {
    _featureController.close();
  }

}
