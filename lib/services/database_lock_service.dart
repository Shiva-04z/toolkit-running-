import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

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
