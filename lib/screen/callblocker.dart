// lib/call_blocker_service.dart
import 'package:flutter/services.dart';

class CallBlockerService {
  static const platform = MethodChannel('com.yourdomain.yourapp/callBlocker');

  // Initialize the service
  static Future<void> initialize() async {
    try {
      await platform.invokeMethod('initialize');
    } on PlatformException catch (e) {
      print("Failed to initialize call blocker: ${e.message}");
    }
  }

  // Enable call blocking
  static Future<void> enableCallBlocking() async {
    try {
      await platform.invokeMethod('enableCallBlocking');
    } on PlatformException catch (e) {
      print("Failed to enable call blocking: ${e.message}");
    }
  }

  // Disable call blocking
  static Future<void> disableCallBlocking() async {
    try {
      await platform.invokeMethod('disableCallBlocking');
    } on PlatformException catch (e) {
      print("Failed to disable call blocking: ${e.message}");
    }
  }
}