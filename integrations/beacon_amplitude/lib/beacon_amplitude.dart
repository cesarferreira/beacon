import 'package:amplitude_flutter/amplitude.dart';
import 'package:amplitude_flutter/events/base_event.dart';
import 'package:beacon/beacon_receiver.dart';

/// A Beacon receiver that forwards events to Amplitude.
///
/// Example usage:
/// ```dart
/// final amplitude = Amplitude(Configuration(apiKey: 'YOUR_API_KEY'));
/// await amplitude.isBuilt;
/// final receiver = AmplitudeReceiver(
///   amplitude: amplitude,
///   defaultParams: {'app_version': '1.0.0'},
/// );
/// Beacon().attach(receiver);
/// ```
class AmplitudeReceiver implements BeaconReceiver {
  /// The Amplitude instance to use for tracking events.
  final Amplitude amplitude;

  /// Default parameters to include with every event.
  final Map<String, dynamic>? defaultParams;

  /// Creates a new Amplitude receiver.
  ///
  /// [amplitude] is the initialized Amplitude instance.
  /// [defaultParams] are optional parameters that will be merged with every event.
  AmplitudeReceiver({
    required this.amplitude,
    this.defaultParams,
  });

  @override
  void initialize() {
    // Amplitude is already initialized, nothing to do here
  }

  @override
  void shutdown() {
    // Flush any pending events
    try {
      amplitude.flush();
    } catch (e) {
      // Ignore errors during shutdown
    }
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

      // Create and track the event with Amplitude
      final event = BaseEvent(eventName, eventProperties: mergedParams);
      amplitude.track(event);
    } catch (e) {
      // Log error but don't throw to avoid breaking the analytics flow
      print('AmplitudeReceiver error: $e');
    }
  }
}
