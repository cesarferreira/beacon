import 'package:flutter/material.dart';
import 'package:beacon_core/beacon.dart';
import 'package:beacon_core/receivers/debug_receiver.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Beacon.attach(DebugReceiver());
  runApp(const BeaconExampleApp());
}

class BeaconExampleApp extends StatelessWidget {
  const BeaconExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beacon Example',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const ExampleHomePage(),
    );
  }
}

class ExampleHomePage extends StatelessWidget {
  const ExampleHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beacon Debug Example')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Press the button to emit a debug event'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                Beacon.emit(
                  'button_pressed',
                  params: {
                    'timestampMs': DateTime.now().millisecondsSinceEpoch,
                    'screen': 'home',
                  },
                );
              },
              child: const Text('Emit Event'),
            ),
          ],
        ),
      ),
    );
  }
}
