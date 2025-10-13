# **📡 Beacon**

<p align="center">
  <img src="assets/logo.png" alt="Beacon Logo" width="200" />
</p>

> A lightweight and extensible Flutter library for managing and logging analytics events.

---

## 🚀 **Features**

- 📦 **Plug-and-Play Analytics**: Easily integrate multiple analytics platforms like Mixpanel, Firebase, or custom solutions.
- 🌐 **Extensible**: Add your own custom receivers for any analytics provider.
- ⚡ **Asynchronous**: Non-blocking event logging ensures smooth app performance.
- 🛠 **Customizable**: Filter events, add default parameters, and transform data effortlessly.
- ✅ **Lifecycle Management**: Initialize and shutdown receivers cleanly.

## Packages

### Core Library
- [`beacon`](./packages/core): Core library for event management.

### Integrations
- [`beacon_mixpanel`](./integrations/beacon_mixpanel): Mixpanel integration.
- [`beacon_firebase`](./integrations/beacon_firebase): Firebase integration.
- [`beacon_amplitude`](./integrations/beacon_amplitude): Amplitude integration.

### Example App
- [`example`](./apps/example): Demo app showcasing the usage of Beacon.

---

## 📖 **Getting Started**

### Installation

Add `beacon_core` and any integration you need to your `pubspec.yaml` file:

```yaml
dependencies:
  beacon_core: ^1.0.0
  beacon_amplitude: ^1.0.0   # or beacon_mixpanel / beacon_firebase
```

Then, fetch the package:

```bash
flutter pub get
```

### Timber-like Quick Start (Debug only)

Get up and running in seconds—similar to Android's Timber:

```dart
import 'package:flutter/material.dart';
import 'package:beacon_core/beacon.dart';
import 'package:beacon_core/receivers/debug_receiver.dart';

void main() {
  // Plant a debug receiver
  Beacon.attach(DebugReceiver());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Beacon Quick Start')),
        body: Center(
          child: FilledButton(
            onPressed: () {
              Beacon.emit('button_pressed', params: {
                'screen': 'home',
                'timestampMs': DateTime.now().millisecondsSinceEpoch,
              });
            },
            child: const Text('Emit Event'),
          ),
        ),
      ),
    );
  }
}
```

---

## 🛠 **Usage**

### Step 1: Import Beacon

```dart
import 'package:beacon_core/beacon.dart';
```

### Step 2: Register Analytics Receivers

Add your desired analytics platforms during app initialization.

#### Only Amplitude

```dart
import 'package:beacon_core/beacon.dart';
import 'package:beacon_amplitude/beacon_amplitude.dart';
import 'package:amplitude_flutter/amplitude.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final amplitude = Amplitude(Configuration(apiKey: 'YOUR_API_KEY'));
  await amplitude.isBuilt;

  Beacon.attach(AmplitudeReceiver(
    amplitude: amplitude,
    defaultParams: {'app_version': '1.0.0'},
  ));

  runApp(const MyApp());
}
```

#### Only Mixpanel

```dart
import 'package:beacon_core/beacon.dart';
import 'package:beacon_mixpanel/beacon_mixpanel.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final mixpanel = await Mixpanel.init('YOUR_PROJECT_TOKEN');

  Beacon.attach(MixpanelReceiver(
    mixpanel: mixpanel,
    defaultParams: {'app_version': '1.0.0'},
  ));

  runApp(const MyApp());
}
```

#### Only Firebase Analytics

```dart
import 'package:beacon_core/beacon.dart';
import 'package:beacon_firebase/beacon_firebase.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final analytics = FirebaseAnalytics.instance;

  Beacon.attach(FirebaseReceiver(
    analytics: analytics,
    defaultParams: {'app_version': '1.0.0'},
  ));

  runApp(const MyApp());
}
```

#### Multiple receivers (attach more than one)

You can attach several receivers at once; Beacon forwards every event to all of them.

```dart
import 'package:flutter/widgets.dart';
import 'package:beacon_core/beacon.dart';
import 'package:beacon_core/receivers/debug_receiver.dart';
import 'package:beacon_mixpanel/beacon_mixpanel.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Console logging for local debugging
  Beacon.attach(DebugReceiver());

  // Mixpanel (add others like Amplitude/Firebase similarly)
  final mixpanel = await Mixpanel.init('YOUR_PROJECT_TOKEN');
  Beacon.attach(MixpanelReceiver(mixpanel: mixpanel));

  runApp(const MyApp());
}
```

### Step 3: Emit Events

Log analytics events anywhere in your app:

```dart
Beacon.emit('button_click', params: {'button_name': 'example_button'});

Beacon.emit('purchase', params: {
  'item_id': '12345',
  'price': 19.99,
  'currency': 'USD',
});
```

### Step 4: Clean Up (Optional)

Shut down all receivers when the app exits:

```dart
@override
void dispose() {
  Beacon.shutdown();
  super.dispose();
}
```

---

## 📦 **Receivers**

Beacon uses **receivers** to handle events for different analytics platforms.

### Built-in Receivers

#### MixpanelReceiver

Logs events to Mixpanel:

```dart
Beacon.attach(MixpanelReceiver(
  mixpanel: mixpanel,
  defaultParams: {
    'app_version': '1.0.0',
    'platform': 'Flutter',
  },
));
```

#### DebugReceiver

Logs events to the console for debugging:

```dart
Beacon.attach(DebugReceiver());
```

### Creating Custom Receivers

Implement the `BeaconReceiver` interface to create your own receiver:

```dart
class MyCustomReceiver implements BeaconReceiver {
  @override
  void initialize() {
    print("Custom receiver initialized");
  }

  @override
  void shutdown() {
    print("Custom receiver shutting down");
  }

  @override
  bool shouldProcess(String eventName) {
    return !eventName.startsWith('debug_');
  }

  @override
  void onEvent(String eventName, Map<String, dynamic> params) {
    print("Custom Event: $eventName, Params: $params");
  }
}
```

Register it like any other receiver:

```dart
Beacon.attach(MyCustomReceiver());
```

---

## 🧪 **Testing**

Run tests from the `packages/core/` directory:

```bash
cd packages/core && flutter test
```

Or use the convenience script from the root:

```bash
./test-all.sh
```

For detailed testing documentation, see [TESTING.md](TESTING.md).

Example unit test for `Beacon`:

```dart
void main() {
  test('Beacon logs events to all registered receivers', () {
    final debugReceiver = DebugReceiver();
    Beacon.attach(debugReceiver);

    expect(() => Beacon.emit('test_event'), prints(contains('test_event')));
  });
}
```

---

## 📖 **API Reference**

### `Beacon` Methods

| Method           | Description                                             |
|-------------------|---------------------------------------------------------|
| `attach()`        | Registers a new analytics receiver.                    |
| `emit()`          | Logs an event to all registered receivers.             |
| `shutdown()`      | Cleans up resources for all receivers.                 |

### `BeaconReceiver` Interface

| Method           | Description                                             |
|-------------------|---------------------------------------------------------|
| `initialize()`    | Initializes the receiver.                              |
| `shutdown()`      | Cleans up the receiver when no longer needed.          |
| `shouldProcess()` | Filters events; return `false` to skip specific events. |
| `onEvent()`       | Handles the analytics event.                           |

---

## 📜 **Changelog**

See [CHANGELOG.md](CHANGELOG.md) for details on updates and new features.

---

## 🛡 **License**

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

---

## 🛠 **Development**

Beacon uses [Melos](https://melos.invertase.dev/) to manage the monorepo structure.

### Setup

```bash
# Install Melos globally (one time)
dart pub global activate melos

# Bootstrap all packages (get dependencies, link packages)
melos bootstrap
```

### Common Commands

```bash
# Run all tests in parallel
melos run test:parallel

# Run all quality checks (format, analyze, test)
melos run check

# Analyze all packages
melos run analyze

# Format all code
melos run format
```

See [TESTING.md](./TESTING.md) for more details on testing and available commands.

---

## 🙌 **Contributing**

We welcome contributions! Here's how you can help:

1. Fork the repository.
2. Create a feature branch: `git checkout -b feature-name`.
3. Make your changes and run quality checks: `melos run check`.
4. Commit your changes: `git commit -m 'Add new feature'`.
5. Push to the branch: `git push origin feature-name`.
6. Open a pull request.

---

## 📫 **Contact**

For questions or suggestions, feel free to reach out:

- **GitHub**: [Beacon on GitHub](https://github.com/cesarferreira/beacon)
- **Twitter**: [@cesarmcferreira](https://twitter.com/cesarmcferreira)

---

## 🔗 **Resources**

- [Mixpanel Documentation](https://developer.mixpanel.com/docs/flutter)
- [Firebase Analytics](https://firebase.google.com/docs/analytics)
- [Flutter Packages](https://pub.dev)

