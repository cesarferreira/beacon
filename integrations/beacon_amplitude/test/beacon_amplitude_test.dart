import 'package:amplitude_flutter/amplitude.dart';
import 'package:amplitude_flutter/events/base_event.dart';
import 'package:beacon_amplitude/beacon_amplitude.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'beacon_amplitude_test.mocks.dart';

@GenerateMocks([Amplitude])
void main() {
  group('AmplitudeReceiver', () {
    late MockAmplitude mockAmplitude;
    late AmplitudeReceiver receiver;

    setUp(() {
      mockAmplitude = MockAmplitude();
      receiver = AmplitudeReceiver(amplitude: mockAmplitude);
    });

    test('initialize does not throw', () {
      expect(() => receiver.initialize(), returnsNormally);
    });

    test('shutdown calls flush on amplitude', () {
      when(mockAmplitude.flush()).thenAnswer((_) async => {});
      receiver.shutdown();
      verify(mockAmplitude.flush()).called(1);
    });

    test('shutdown handles errors gracefully', () {
      when(mockAmplitude.flush()).thenThrow(Exception('Flush error'));
      expect(() => receiver.shutdown(), returnsNormally);
    });

    test('shouldProcess returns true by default', () {
      expect(receiver.shouldProcess('any_event'), isTrue);
    });

    test('onEvent tracks event with Amplitude', () {
      when(mockAmplitude.track(any)).thenAnswer((_) async => {});

      const eventName = 'button_clicked';
      final params = {'button': 'submit', 'screen': 'home'};

      receiver.onEvent(eventName, params);

      final captured = verify(mockAmplitude.track(captureAny)).captured;
      expect(captured.length, 1);
      final event = captured[0] as BaseEvent;
      expect(event.eventType, eventName);
      expect(event.eventProperties, params);
    });

    test('onEvent handles empty parameters', () {
      when(mockAmplitude.track(any)).thenAnswer((_) async => {});

      const eventName = 'screen_view';
      final params = <String, dynamic>{};

      receiver.onEvent(eventName, params);

      final captured = verify(mockAmplitude.track(captureAny)).captured;
      expect(captured.length, 1);
      final event = captured[0] as BaseEvent;
      expect(event.eventType, eventName);
      expect(event.eventProperties, params);
    });

    test('onEvent merges default parameters with event parameters', () {
      when(mockAmplitude.track(any)).thenAnswer((_) async => {});

      final defaultParams = {'app_version': '1.0.0', 'platform': 'mobile'};
      receiver = AmplitudeReceiver(
        amplitude: mockAmplitude,
        defaultParams: defaultParams,
      );

      const eventName = 'purchase';
      final eventParams = {'item_id': '123', 'price': 9.99};
      final expectedParams = {
        'app_version': '1.0.0',
        'platform': 'mobile',
        'item_id': '123',
        'price': 9.99,
      };

      receiver.onEvent(eventName, eventParams);

      final captured = verify(mockAmplitude.track(captureAny)).captured;
      expect(captured.length, 1);
      final event = captured[0] as BaseEvent;
      expect(event.eventType, eventName);
      expect(event.eventProperties, expectedParams);
    });

    test('event parameters override default parameters', () {
      when(mockAmplitude.track(any)).thenAnswer((_) async => {});

      final defaultParams = {'platform': 'mobile', 'version': '1.0'};
      receiver = AmplitudeReceiver(
        amplitude: mockAmplitude,
        defaultParams: defaultParams,
      );

      const eventName = 'test_event';
      final eventParams = {'platform': 'web'};
      final expectedParams = {'platform': 'web', 'version': '1.0'};

      receiver.onEvent(eventName, eventParams);

      final captured = verify(mockAmplitude.track(captureAny)).captured;
      expect(captured.length, 1);
      final event = captured[0] as BaseEvent;
      expect(event.eventType, eventName);
      expect(event.eventProperties, expectedParams);
    });

    test('onEvent handles tracking errors gracefully', () {
      when(mockAmplitude.track(any)).thenThrow(Exception('Tracking error'));

      expect(
        () => receiver.onEvent('test_event', {'key': 'value'}),
        returnsNormally,
      );
    });

    test('onEvent with null default parameters works correctly', () {
      when(mockAmplitude.track(any)).thenAnswer((_) async => {});

      receiver = AmplitudeReceiver(
        amplitude: mockAmplitude,
        defaultParams: null,
      );

      const eventName = 'test_event';
      final params = {'key': 'value'};

      receiver.onEvent(eventName, params);

      final captured = verify(mockAmplitude.track(captureAny)).captured;
      expect(captured.length, 1);
      final event = captured[0] as BaseEvent;
      expect(event.eventType, eventName);
      expect(event.eventProperties, params);
    });

    test('multiple events are tracked correctly', () {
      when(mockAmplitude.track(any)).thenAnswer((_) async => {});

      receiver.onEvent('event1', {'param1': 'value1'});
      receiver.onEvent('event2', {'param2': 'value2'});
      receiver.onEvent('event3', {'param3': 'value3'});

      final captured = verify(mockAmplitude.track(captureAny)).captured;
      expect(captured.length, 3);

      final event1 = captured[0] as BaseEvent;
      expect(event1.eventType, 'event1');
      expect(event1.eventProperties, {'param1': 'value1'});

      final event2 = captured[1] as BaseEvent;
      expect(event2.eventType, 'event2');
      expect(event2.eventProperties, {'param2': 'value2'});

      final event3 = captured[2] as BaseEvent;
      expect(event3.eventType, 'event3');
      expect(event3.eventProperties, {'param3': 'value3'});
    });

    test('receiver lifecycle works correctly', () {
      when(mockAmplitude.track(any)).thenAnswer((_) async => {});
      when(mockAmplitude.flush()).thenAnswer((_) async => {});

      receiver.initialize();
      receiver.onEvent('test', {});
      receiver.shutdown();

      final captured = verify(mockAmplitude.track(captureAny)).captured;
      expect(captured.length, 1);
      final event = captured[0] as BaseEvent;
      expect(event.eventType, 'test');
      verify(mockAmplitude.flush()).called(1);
    });

    test('onEvent with various data types in parameters', () {
      when(mockAmplitude.track(any)).thenAnswer((_) async => {});

      const eventName = 'complex_event';
      final params = {
        'string_value': 'test',
        'int_value': 42,
        'double_value': 3.14,
        'bool_value': true,
        'list_value': [1, 2, 3],
        'map_value': {'nested': 'value'},
      };

      receiver.onEvent(eventName, params);

      final captured = verify(mockAmplitude.track(captureAny)).captured;
      expect(captured.length, 1);
      final event = captured[0] as BaseEvent;
      expect(event.eventType, eventName);
      expect(event.eventProperties, params);
    });

    test('onEvent preserves event name as is', () {
      when(mockAmplitude.track(any)).thenAnswer((_) async => {});

      // Unlike Firebase, Amplitude doesn't require event name sanitization
      const eventName = 'Button Clicked!';
      final params = {'key': 'value'};

      receiver.onEvent(eventName, params);

      final captured = verify(mockAmplitude.track(captureAny)).captured;
      expect(captured.length, 1);
      final event = captured[0] as BaseEvent;
      expect(event.eventType, eventName);
      expect(event.eventProperties, params);
    });
  });
}
