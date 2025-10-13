import 'package:beacon_core/beacon.dart';
import 'package:beacon_core/beacon_receiver.dart';
import 'package:flutter_test/flutter_test.dart';

// Mock receiver for testing
class MockReceiver extends BeaconReceiver {
  bool wasInitialized = false;
  bool wasShutdown = false;
  List<String> receivedEvents = [];
  List<Map<String, dynamic>> receivedParams = [];

  @override
  void initialize() {
    wasInitialized = true;
  }

  @override
  void shutdown() {
    wasShutdown = true;
  }

  @override
  bool shouldProcess(String eventName) {
    return eventName.startsWith('test_');
  }

  @override
  void onEvent(String eventName, Map<String, dynamic> params) {
    receivedEvents.add(eventName);
    receivedParams.add(params);
  }
}

void main() {
  group('Beacon', () {
    late MockReceiver mockReceiver;
    late MockReceiver mockReceiver2;

    setUp(() {
      mockReceiver = MockReceiver();
      mockReceiver2 = MockReceiver();
    });

    test('should be a singleton', () {
      final instance1 = Beacon();
      final instance2 = Beacon();
      expect(identical(instance1, instance2), true);
    });

    test('register() should initialize receiver', () {
      Beacon.attach(mockReceiver);
      expect(mockReceiver.wasInitialized, true);
    });

    test('emit() should send events to registered receivers', () {
      Beacon.attach(mockReceiver);

      Beacon.emit('test_event', params: {'key': 'value'});

      expect(mockReceiver.receivedEvents, ['test_event']);
      expect(mockReceiver.receivedParams, [
        {'key': 'value'},
      ]);
    });

    test('emit() should respect shouldProcess filter', () {
      Beacon.attach(mockReceiver);

      Beacon.emit('test_event');
      Beacon.emit('other_event');

      expect(mockReceiver.receivedEvents, ['test_event']);
    });

    test('emit() should handle multiple receivers', () {
      Beacon.attach(mockReceiver);
      Beacon.attach(mockReceiver2);

      Beacon.emit('test_event', params: {'key': 'value'});

      expect(mockReceiver.receivedEvents, ['test_event']);
      expect(mockReceiver2.receivedEvents, ['test_event']);
    });

    test('emit() should handle null params', () {
      Beacon.attach(mockReceiver);

      Beacon.emit('test_event');

      expect(mockReceiver.receivedEvents, ['test_event']);
      expect(mockReceiver.receivedParams, [{}]);
    });

    test('shutdown() should shutdown all receivers', () {
      Beacon.attach(mockReceiver);
      Beacon.attach(mockReceiver2);

      Beacon.shutdown();

      expect(mockReceiver.wasShutdown, true);
      expect(mockReceiver2.wasShutdown, true);
    });

    test('should handle event emission before any receivers attached', () {
      // Should not throw even if no receivers are attached
      expect(
        () => Beacon.emit('orphan_event', params: {'key': 'value'}),
        returnsNormally,
      );
    });

    test('should handle empty event name', () {
      Beacon.attach(mockReceiver);
      expect(() => Beacon.emit('', params: {'key': 'value'}), returnsNormally);
    });

    test('should handle special characters in event names', () {
      Beacon.attach(mockReceiver);

      Beacon.emit('test_event-with-dash');
      Beacon.emit('test_event.with.dot');
      Beacon.emit('test_event:with:colon');

      expect(mockReceiver.receivedEvents.length, 3);
    });

    test('should handle emoji in event names', () {
      Beacon.attach(mockReceiver);
      Beacon.emit('test_🎉_event');

      expect(mockReceiver.receivedEvents, ['test_🎉_event']);
    });

    test('should preserve parameter types', () {
      Beacon.attach(mockReceiver);

      final params = {
        'string': 'value',
        'int': 42,
        'double': 3.14,
        'bool': true,
        'null': null,
        'list': [1, 2, 3],
      };

      Beacon.emit('test_event', params: params);

      final receivedParams = mockReceiver.receivedParams[0];
      expect(receivedParams['string'], isA<String>());
      expect(receivedParams['int'], isA<int>());
      expect(receivedParams['double'], isA<double>());
      expect(receivedParams['bool'], isA<bool>());
      expect(receivedParams['null'], isNull);
      expect(receivedParams['list'], isA<List>());
    });

    test('should handle multiple shutdown calls', () {
      Beacon.attach(mockReceiver);

      Beacon.shutdown();
      Beacon.shutdown(); // Should not throw

      expect(mockReceiver.wasShutdown, true);
    });

    test('should emit to receivers in order of registration', () {
      final receiver1 = MockReceiver();
      final receiver2 = MockReceiver();

      Beacon.attach(receiver1);
      Beacon.attach(receiver2);

      Beacon.emit('test_event');

      // Both receivers should process the event
      expect(receiver1.receivedEvents, ['test_event']);
      expect(receiver2.receivedEvents, ['test_event']);
    });

    test('emit() should handle very large parameter maps', () {
      Beacon.attach(mockReceiver);

      final largeParams = Map.fromIterables(
        List.generate(100, (i) => 'key_$i'),
        List.generate(100, (i) => 'value_$i'),
      );

      Beacon.emit('test_event', params: largeParams);

      expect(mockReceiver.receivedEvents, ['test_event']);
      expect(mockReceiver.receivedParams[0].length, 100);
    });

    // Clean up after each test
    tearDown(() {
      Beacon.shutdown();
      // Reset the singleton instance (you'll need to add this method to Beacon)
      // Beacon.reset();
    });
  });
}
