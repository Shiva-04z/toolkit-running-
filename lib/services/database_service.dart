import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DatabaseService {
  late final String userId;
  late final String _baseUrl;

  final StreamController<List<String>> _appsController =
  StreamController<List<String>>.broadcast();

  Stream<List<String>> get appsStream => _appsController.stream;

  /// Private constructor
  DatabaseService._(this.userId) {
    _baseUrl =
    "https://keygenration-default-rtdb.firebaseio.com/users/$userId/features/apps.json";
  }

  /// Public constructor (looks like DatabaseService())
  factory DatabaseService() {
    throw Exception(
        "❌ Use DatabaseService.init() instead of DatabaseService() directly.");
  }

  /// Use this to actually create it
  static Future<DatabaseService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('userId') ?? "";
    return DatabaseService._(id);
  }

  /// One-time fetch
  Future<List<String>> getAllAppData() async {
    final response = await http.get(Uri.parse(_baseUrl));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List) {
        return data.cast<String>();
      }
    }
    return [];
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
            final packages = data.cast<String>();
            _appsController.add(packages);
          }
        } catch (e) {
          debugPrint("⚠️ Error parsing RTDB stream: $e");
        }
      }
    });
  }

  void dispose() {
    _appsController.close();
  }

}
