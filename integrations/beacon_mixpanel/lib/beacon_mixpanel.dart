import 'package:beacon/beacon_receiver.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';

/// A Beacon receiver that forwards events to Mixpanel.
///
/// Example usage:
/// ```dart
/// final mixpanel = await Mixpanel.init('YOUR_PROJECT_TOKEN');
/// final receiver = MixpanelReceiver(
///   mixpanel: mixpanel,
///   defaultParams: {'app_version': '1.0.0'},
/// );
/// Beacon().attach(receiver);
/// ```
class MixpanelReceiver implements BeaconReceiver {
  /// The Mixpanel instance to use for tracking events.
  final Mixpanel mixpanel;

  /// Default parameters to include with every event.
  final Map<String, dynamic>? defaultParams;

  /// Creates a new Mixpanel receiver.
  ///
  /// [mixpanel] is the initialized Mixpanel instance.
  /// [defaultParams] are optional parameters that will be merged with every event.
  MixpanelReceiver({
    required this.mixpanel,
    this.defaultParams,
  });

  @override
  void initialize() {
    // Mixpanel is already initialized, nothing to do here
  }

  @override
  void shutdown() {
    // Flush any pending events
    try {
      mixpanel.flush();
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

      // Track the event with Mixpanel
      mixpanel.track(eventName, properties: mergedParams);
    } catch (e) {
      // Log error but don't throw to avoid breaking the analytics flow
      print('MixpanelReceiver error: $e');
    }
  }
}
