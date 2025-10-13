import 'package:beacon_firebase/beacon_firebase.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'beacon_firebase_test.mocks.dart';

@GenerateMocks([FirebaseAnalytics])
void main() {
  group('FirebaseReceiver', () {
    late MockFirebaseAnalytics mockAnalytics;
    late FirebaseReceiver receiver;

    setUp(() {
      mockAnalytics = MockFirebaseAnalytics();
      receiver = FirebaseReceiver(analytics: mockAnalytics);
    });

    test('initialize does not throw', () {
      expect(() => receiver.initialize(), returnsNormally);
    });

    test('shutdown does not throw', () {
      expect(() => receiver.shutdown(), returnsNormally);
    });

    test('shouldProcess returns true by default', () {
      expect(receiver.shouldProcess('any_event'), isTrue);
    });

    test('onEvent logs event with Firebase Analytics', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      const eventName = 'button_clicked';
      final params = {'button': 'submit', 'screen': 'home'};

      receiver.onEvent(eventName, params);

      verify(
        mockAnalytics.logEvent(
          name: eventName,
          parameters: params.cast<String, Object>(),
        ),
      ).called(1);
    });

    test('onEvent handles empty parameters', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      const eventName = 'screen_view';
      final params = <String, dynamic>{};

      receiver.onEvent(eventName, params);

      verify(
        mockAnalytics.logEvent(
          name: eventName,
          parameters: params.cast<String, Object>(),
        ),
      ).called(1);
    });

    test('onEvent merges default parameters with event parameters', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      final defaultParams = {'app_version': '1.0.0', 'platform': 'mobile'};
      receiver = FirebaseReceiver(
        analytics: mockAnalytics,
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

      verify(
        mockAnalytics.logEvent(
          name: eventName,
          parameters: expectedParams.cast<String, Object>(),
        ),
      ).called(1);
    });

    test('event parameters override default parameters', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      final defaultParams = {'platform': 'mobile', 'version': '1.0'};
      receiver = FirebaseReceiver(
        analytics: mockAnalytics,
        defaultParams: defaultParams,
      );

      const eventName = 'test_event';
      final eventParams = {'platform': 'web'};
      final expectedParams = {'platform': 'web', 'version': '1.0'};

      receiver.onEvent(eventName, eventParams);

      verify(
        mockAnalytics.logEvent(
          name: eventName,
          parameters: expectedParams.cast<String, Object>(),
        ),
      ).called(1);
    });

    test('onEvent sanitizes event names with spaces', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      receiver.onEvent('Button Clicked', {});

      verify(
        mockAnalytics.logEvent(
          name: 'Button_Clicked',
          parameters: <String, Object>{},
        ),
      ).called(1);
    });

    test('onEvent sanitizes event names with special characters', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      receiver.onEvent('purchase-complete!', {});

      verify(
        mockAnalytics.logEvent(
          name: 'purchase_complete_',
          parameters: <String, Object>{},
        ),
      ).called(1);
    });

    test('onEvent adds prefix to event names starting with numbers', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      receiver.onEvent('123event', {});

      verify(
        mockAnalytics.logEvent(
          name: 'event_123event',
          parameters: <String, Object>{},
        ),
      ).called(1);
    });

    test('onEvent truncates long event names to 40 characters', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      const longEventName =
          'this_is_a_very_long_event_name_that_exceeds_forty_characters';
      receiver.onEvent(longEventName, {});

      final captured = verify(
        mockAnalytics.logEvent(
          name: captureAnyNamed('name'),
          parameters: <String, Object>{},
        ),
      ).captured;

      expect(captured[0].toString().length, equals(40));
    });

    test('onEvent handles tracking errors gracefully', () {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenThrow(Exception('Logging error'));

      expect(
        () => receiver.onEvent('test_event', {'key': 'value'}),
        returnsNormally,
      );
    });

    test('onEvent with null default parameters works correctly', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      receiver = FirebaseReceiver(
        analytics: mockAnalytics,
        defaultParams: null,
      );

      const eventName = 'test_event';
      final params = {'key': 'value'};

      receiver.onEvent(eventName, params);

      verify(
        mockAnalytics.logEvent(
          name: eventName,
          parameters: params.cast<String, Object>(),
        ),
      ).called(1);
    });

    test('multiple events are tracked correctly', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      receiver.onEvent('event1', {'param1': 'value1'});
      receiver.onEvent('event2', {'param2': 'value2'});
      receiver.onEvent('event3', {'param3': 'value3'});

      verify(
        mockAnalytics.logEvent(
          name: 'event1',
          parameters: {'param1': 'value1'}.cast<String, Object>(),
        ),
      ).called(1);
      verify(
        mockAnalytics.logEvent(
          name: 'event2',
          parameters: {'param2': 'value2'}.cast<String, Object>(),
        ),
      ).called(1);
      verify(
        mockAnalytics.logEvent(
          name: 'event3',
          parameters: {'param3': 'value3'}.cast<String, Object>(),
        ),
      ).called(1);
    });

    test('receiver lifecycle works correctly', () async {
      when(
        mockAnalytics.logEvent(
          name: anyNamed('name'),
          parameters: anyNamed('parameters'),
        ),
      ).thenAnswer((_) async => {});

      receiver.initialize();
      receiver.onEvent('test', {});
      receiver.shutdown();

      verify(
        mockAnalytics.logEvent(name: 'test', parameters: <String, Object>{}),
      ).called(1);
    });
  });
}
