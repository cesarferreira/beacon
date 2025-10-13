import 'package:beacon_mixpanel/beacon_mixpanel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'beacon_mixpanel_test.mocks.dart';

@GenerateMocks([Mixpanel])
void main() {
  group('MixpanelReceiver', () {
    late MockMixpanel mockMixpanel;
    late MixpanelReceiver receiver;

    setUp(() {
      mockMixpanel = MockMixpanel();
      receiver = MixpanelReceiver(mixpanel: mockMixpanel);
    });

    test('initialize does not throw', () {
      expect(() => receiver.initialize(), returnsNormally);
    });

    test('shutdown calls flush on mixpanel', () {
      receiver.shutdown();
      verify(mockMixpanel.flush()).called(1);
    });

    test('shutdown handles errors gracefully', () {
      when(mockMixpanel.flush()).thenThrow(Exception('Flush error'));
      expect(() => receiver.shutdown(), returnsNormally);
    });

    test('shouldProcess returns true by default', () {
      expect(receiver.shouldProcess('any_event'), isTrue);
    });

    test('onEvent tracks event with Mixpanel', () {
      const eventName = 'button_clicked';
      final params = {'button': 'submit', 'screen': 'home'};

      receiver.onEvent(eventName, params);

      verify(mockMixpanel.track(eventName, properties: params)).called(1);
    });

    test('onEvent handles empty parameters', () {
      const eventName = 'screen_view';
      final params = <String, dynamic>{};

      receiver.onEvent(eventName, params);

      verify(mockMixpanel.track(eventName, properties: params)).called(1);
    });

    test('onEvent merges default parameters with event parameters', () {
      final defaultParams = {'app_version': '1.0.0', 'platform': 'mobile'};
      receiver = MixpanelReceiver(
        mixpanel: mockMixpanel,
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
        mockMixpanel.track(eventName, properties: expectedParams),
      ).called(1);
    });

    test('event parameters override default parameters', () {
      final defaultParams = {'platform': 'mobile', 'version': '1.0'};
      receiver = MixpanelReceiver(
        mixpanel: mockMixpanel,
        defaultParams: defaultParams,
      );

      const eventName = 'test_event';
      final eventParams = {'platform': 'web'};
      final expectedParams = {'platform': 'web', 'version': '1.0'};

      receiver.onEvent(eventName, eventParams);

      verify(
        mockMixpanel.track(eventName, properties: expectedParams),
      ).called(1);
    });

    test('onEvent handles tracking errors gracefully', () {
      when(
        mockMixpanel.track(any, properties: anyNamed('properties')),
      ).thenThrow(Exception('Tracking error'));

      expect(
        () => receiver.onEvent('test_event', {'key': 'value'}),
        returnsNormally,
      );
    });

    test('onEvent with null default parameters works correctly', () {
      receiver = MixpanelReceiver(mixpanel: mockMixpanel, defaultParams: null);

      const eventName = 'test_event';
      final params = {'key': 'value'};

      receiver.onEvent(eventName, params);

      verify(mockMixpanel.track(eventName, properties: params)).called(1);
    });

    test('multiple events are tracked correctly', () {
      receiver.onEvent('event1', {'param1': 'value1'});
      receiver.onEvent('event2', {'param2': 'value2'});
      receiver.onEvent('event3', {'param3': 'value3'});

      verify(
        mockMixpanel.track('event1', properties: {'param1': 'value1'}),
      ).called(1);
      verify(
        mockMixpanel.track('event2', properties: {'param2': 'value2'}),
      ).called(1);
      verify(
        mockMixpanel.track('event3', properties: {'param3': 'value3'}),
      ).called(1);
    });

    test('receiver lifecycle works correctly', () {
      receiver.initialize();
      receiver.onEvent('test', {});
      receiver.shutdown();

      verify(mockMixpanel.track('test', properties: {})).called(1);
      verify(mockMixpanel.flush()).called(1);
    });
  });
}
