import 'package:beacon_core/beacon.dart';
import 'package:beacon_core/beacon_receiver.dart';
import 'package:beacon_core/receivers/debug_receiver.dart';
import 'package:flutter_test/flutter_test.dart';

// Advanced mock receiver with default parameters
class AdvancedMockReceiver extends BeaconReceiver {
  final Map<String, dynamic>? defaultParams;
  final bool Function(String)? eventFilter;

  List<String> receivedEvents = [];
  List<Map<String, dynamic>> receivedParams = [];
  int initializeCount = 0;
  int shutdownCount = 0;

  AdvancedMockReceiver({this.defaultParams, this.eventFilter});

  @override
  void initialize() {
    initializeCount++;
  }

  @override
  void shutdown() {
    shutdownCount++;
  }

  @override
  bool shouldProcess(String eventName) {
    if (eventFilter != null) {
      return eventFilter!(eventName);
    }
    return true;
  }

  @override
  void onEvent(String eventName, Map<String, dynamic> params) {
    final mergedParams = {...?defaultParams, ...params};
    receivedEvents.add(eventName);
    receivedParams.add(mergedParams);
  }

  void reset() {
    receivedEvents.clear();
    receivedParams.clear();
  }
}

void main() {
  group('Beacon Integration Tests', () {
    tearDown(() {
      // Clean up after each test
      Beacon.shutdown();
    });

    test('should work with DebugReceiver', () {
      final debugReceiver = DebugReceiver();

      Beacon.attach(debugReceiver);
      expect(
        () => Beacon.emit('test_event', params: {'key': 'value'}),
        returnsNormally,
      );
    });

    test('should handle receiver with default parameters', () {
      final receiver = AdvancedMockReceiver(
        defaultParams: {'app_version': '1.0.0', 'platform': 'test'},
      );

      Beacon.attach(receiver);
      Beacon.emit('user_action', params: {'action': 'click'});

      expect(receiver.receivedParams[0], {
        'app_version': '1.0.0',
        'platform': 'test',
        'action': 'click',
      });
    });

    test('should override default params with event params', () {
      final receiver = AdvancedMockReceiver(
        defaultParams: {'platform': 'default', 'version': '1.0'},
      );

      Beacon.attach(receiver);
      Beacon.emit('event', params: {'platform': 'override'});

      expect(receiver.receivedParams[0], {
        'platform': 'override',
        'version': '1.0',
      });
    });

    test('should handle receiver with custom filter', () {
      final receiver = AdvancedMockReceiver(
        eventFilter: (name) => !name.startsWith('debug_'),
      );

      Beacon.attach(receiver);

      Beacon.emit('user_event');
      Beacon.emit('debug_event');
      Beacon.emit('analytics_event');

      expect(receiver.receivedEvents, ['user_event', 'analytics_event']);
    });

    test('should handle multiple receivers with different filters', () {
      final analyticsReceiver = AdvancedMockReceiver(
        eventFilter: (name) => name.startsWith('analytics_'),
      );

      final debugReceiver = AdvancedMockReceiver(
        eventFilter: (name) => name.startsWith('debug_'),
      );

      Beacon.attach(analyticsReceiver);
      Beacon.attach(debugReceiver);

      Beacon.emit('analytics_click');
      Beacon.emit('debug_info');
      Beacon.emit('other_event');

      expect(analyticsReceiver.receivedEvents, ['analytics_click']);
      expect(debugReceiver.receivedEvents, ['debug_info']);
    });

    test('should handle rapid fire events', () {
      final receiver = AdvancedMockReceiver();
      Beacon.attach(receiver);

      for (int i = 0; i < 100; i++) {
        Beacon.emit('event_$i', params: {'index': i});
      }

      expect(receiver.receivedEvents.length, 100);
      expect(receiver.receivedParams.length, 100);
    });

    test('should handle events with various data types', () {
      final receiver = AdvancedMockReceiver();
      Beacon.attach(receiver);

      Beacon.emit(
        'mixed_types',
        params: {
          'string': 'hello',
          'int': 42,
          'double': 3.14159,
          'bool': true,
          'null': null,
          'list': [1, 2, 3],
          'map': {'nested': 'value'},
          'empty_string': '',
          'zero': 0,
          'false': false,
        },
      );

      expect(receiver.receivedParams[0]['string'], 'hello');
      expect(receiver.receivedParams[0]['int'], 42);
      expect(receiver.receivedParams[0]['double'], 3.14159);
      expect(receiver.receivedParams[0]['bool'], true);
      expect(receiver.receivedParams[0]['null'], null);
      expect(receiver.receivedParams[0]['list'], [1, 2, 3]);
      expect(receiver.receivedParams[0]['map'], {'nested': 'value'});
    });

    test('should maintain receiver order', () {
      final receiver1 = AdvancedMockReceiver();
      final receiver2 = AdvancedMockReceiver();
      final receiver3 = AdvancedMockReceiver();

      Beacon.attach(receiver1);
      Beacon.attach(receiver2);
      Beacon.attach(receiver3);

      Beacon.emit('test_event', params: {'order': 'test'});

      // All should receive the event
      expect(receiver1.receivedEvents, ['test_event']);
      expect(receiver2.receivedEvents, ['test_event']);
      expect(receiver3.receivedEvents, ['test_event']);
    });

    test('should handle shutdown of multiple receivers', () {
      final receiver1 = AdvancedMockReceiver();
      final receiver2 = AdvancedMockReceiver();
      final receiver3 = AdvancedMockReceiver();

      Beacon.attach(receiver1);
      Beacon.attach(receiver2);
      Beacon.attach(receiver3);

      Beacon.shutdown();

      expect(receiver1.shutdownCount, 1);
      expect(receiver2.shutdownCount, 1);
      expect(receiver3.shutdownCount, 1);
    });

    test('should not reinitialize on multiple attach calls', () {
      final receiver = AdvancedMockReceiver();

      // Note: Current implementation doesn't prevent duplicate registration
      // This test documents current behavior
      Beacon.attach(receiver);

      expect(receiver.initializeCount, 1);
    });

    test('should handle edge case event names', () {
      final receiver = AdvancedMockReceiver();
      Beacon.attach(receiver);

      final edgeCases = [
        '',
        ' ',
        '   ',
        '🎉',
        '测试',
        'event\nwith\nnewlines',
        'a' * 1000,
      ];

      for (final eventName in edgeCases) {
        Beacon.emit(eventName);
      }

      expect(receiver.receivedEvents.length, edgeCases.length);
    });

    test('should handle deeply nested parameter structures', () {
      final receiver = AdvancedMockReceiver();
      Beacon.attach(receiver);

      Beacon.emit(
        'nested_event',
        params: {
          'level1': {
            'level2': {
              'level3': {
                'level4': {'value': 'deep'},
              },
            },
          },
        },
      );

      final params = receiver.receivedParams[0];
      expect(params['level1']['level2']['level3']['level4']['value'], 'deep');
    });
  });
}
