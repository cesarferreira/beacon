import 'package:beacon_core/receivers/debug_receiver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DebugReceiver', () {
    late DebugReceiver receiver;

    setUp(() {
      receiver = DebugReceiver();
    });

    test('should initialize successfully', () {
      // Should not throw
      expect(() => receiver.initialize(), returnsNormally);
    });

    test('should shutdown successfully', () {
      receiver.initialize();
      // Should not throw
      expect(() => receiver.shutdown(), returnsNormally);
    });

    test('shouldProcess() should return true for all events', () {
      expect(receiver.shouldProcess('any_event'), true);
      expect(receiver.shouldProcess('test_event'), true);
      expect(receiver.shouldProcess(''), true);
      expect(receiver.shouldProcess('debug_event'), true);
    });

    test('onEvent() should handle empty event names', () {
      // Should not throw
      expect(() => receiver.onEvent('', {}), returnsNormally);
    });

    test('onEvent() should handle empty parameters', () {
      // Should not throw
      expect(() => receiver.onEvent('test_event', {}), returnsNormally);
    });

    test('onEvent() should handle complex parameters', () {
      final complexParams = {
        'string': 'value',
        'number': 42,
        'double': 3.14,
        'bool': true,
        'null': null,
        'list': [1, 2, 3],
        'map': {'nested': 'value'},
      };

      // Should not throw
      expect(
        () => receiver.onEvent('complex_event', complexParams),
        returnsNormally,
      );
    });

    test('onEvent() should handle special characters in event names', () {
      final specialNames = [
        'event-with-dashes',
        'event_with_underscores',
        'event.with.dots',
        'event:with:colons',
        'event/with/slashes',
        'event with spaces',
      ];

      for (final name in specialNames) {
        expect(() => receiver.onEvent(name, {}), returnsNormally);
      }
    });

    test('onEvent() should handle very long event names', () {
      final longEventName = 'a' * 1000;
      expect(() => receiver.onEvent(longEventName, {}), returnsNormally);
    });

    test('onEvent() should handle very large parameter maps', () {
      final largeParams = Map.fromIterables(
        List.generate(100, (i) => 'key_$i'),
        List.generate(100, (i) => 'value_$i'),
      );

      expect(
        () => receiver.onEvent('large_event', largeParams),
        returnsNormally,
      );
    });

    test('should work through full lifecycle', () {
      // Initialize
      receiver.initialize();

      // Process various events
      receiver.onEvent('event1', {'param1': 'value1'});
      receiver.onEvent('event2', {'param2': 'value2'});

      // Shutdown
      receiver.shutdown();

      // Should still work after shutdown (no state management)
      expect(() => receiver.onEvent('event3', {}), returnsNormally);
    });
  });
}
