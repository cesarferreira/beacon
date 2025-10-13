import 'package:beacon/beacon_receiver.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

/// A Beacon receiver that forwards events to Firebase Analytics.
///
/// Example usage:
/// ```dart
/// final analytics = FirebaseAnalytics.instance;
/// final receiver = FirebaseReceiver(
///   analytics: analytics,
///   defaultParams: {'app_version': '1.0.0'},
/// );
/// Beacon().attach(receiver);
/// ```
class FirebaseReceiver implements BeaconReceiver {
  /// The Firebase Analytics instance to use for tracking events.
  final FirebaseAnalytics analytics;

  /// Default parameters to include with every event.
  final Map<String, dynamic>? defaultParams;

  /// Creates a new Firebase Analytics receiver.
  ///
  /// [analytics] is the initialized FirebaseAnalytics instance.
  /// [defaultParams] are optional parameters that will be merged with every event.
  FirebaseReceiver({
    required this.analytics,
    this.defaultParams,
  });

  @override
  void initialize() {
    // Firebase Analytics is already initialized, nothing to do here
  }

  @override
  void shutdown() {
    // Firebase Analytics doesn't require explicit shutdown
  }

  @override
  bool shouldProcess(String eventName) {
    // Process all events by default
    return true;
  }

  @override
  void onEvent(String eventName, Map<String, dynamic> params) {
    try {
      // Merge default params with event params (event params take precedence)
      final mergedParams = {
        ...?defaultParams,
        ...params,
      };

      // Sanitize event name for Firebase (replace spaces with underscores, lowercase)
      final sanitizedEventName = _sanitizeEventName(eventName);

      // Cast to Map<String, Object> as required by Firebase Analytics
      final firebaseParams = mergedParams.cast<String, Object>();

      // Log the event with Firebase Analytics
      analytics.logEvent(
        name: sanitizedEventName,
        parameters: firebaseParams,
      );
    } catch (e) {
      // Log error but don't throw to avoid breaking the analytics flow
      print('FirebaseReceiver error: $e');
    }
  }

  /// Sanitizes event names to comply with Firebase Analytics requirements.
  ///
  /// Firebase event names must:
  /// - Start with a letter
  /// - Contain only alphanumeric characters and underscores
  /// - Be no longer than 40 characters
  String _sanitizeEventName(String eventName) {
    // Replace spaces and special characters with underscores
    var sanitized = eventName.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');

    // Ensure it starts with a letter
    if (sanitized.isNotEmpty && !RegExp(r'^[a-zA-Z]').hasMatch(sanitized)) {
      sanitized = 'event_$sanitized';
    }

    // Limit to 40 characters
    if (sanitized.length > 40) {
      sanitized = sanitized.substring(0, 40);
    }

    return sanitized;
  }
}
