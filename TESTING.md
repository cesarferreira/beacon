# Beacon Testing Overview

## Running Tests with Melos

Beacon uses [Melos](https://melos.invertase.dev/) to manage the monorepo structure.

### Quick Start

```bash
# Install Melos globally (one time)
dart pub global activate melos

# Bootstrap all packages (get dependencies, link packages)
melos bootstrap

# Run all tests in parallel (fastest!)
melos run test:parallel

# Run all tests sequentially
melos run test

# Run all quality checks (format, analyze, test)
melos run check
```

### Available Commands

```bash
# Testing
melos run test                # Run tests in all packages
melos run test:parallel       # Run tests in parallel (faster!)
melos run test:coverage       # Run tests with coverage

# Code Quality
melos run analyze             # Analyze all packages
melos run format              # Format all code
melos run format:check        # Check formatting without changes
melos run fix                 # Apply automated fixes
melos run check               # Run all quality checks

# Dependencies
melos bootstrap               # Get dependencies for all packages
melos run get                 # Run pub get in all packages
melos run outdated            # Check for outdated dependencies

# Build
melos run build:runner        # Generate code (mocks, etc.)
melos run clean               # Clean all packages

# Selective execution
melos run test --scope="beacon_*"     # Run tests only in integration packages
melos run test --scope="core"         # Run tests only in core package
melos run test --ignore="beacon_amplitude"  # Run tests excluding amplitude
```

## Test Suite Status

✅ **All 83 tests passing** (42 core + 41 integrations)

## Test Files

### 1. `beacon_test.dart` - Core Beacon Tests (17 tests)
Tests the main `Beacon` singleton class functionality:
- ✅ Singleton pattern implementation
- ✅ Receiver registration and initialization
- ✅ Event emission to registered receivers
- ✅ Event filtering via `shouldProcess()`
- ✅ Multiple receivers handling
- ✅ Null parameter handling
- ✅ Shutdown behavior
- ✅ Empty event names
- ✅ Special characters in event names (emoji, dashes, dots, colons)
- ✅ Parameter type preservation
- ✅ Multiple shutdown calls
- ✅ Receiver ordering
- ✅ Large parameter maps (100+ keys)
- ✅ Events before receivers attached

### 2. `beacon_receiver_test.dart` - Receiver Interface Tests (5 tests)
Tests the `BeaconReceiver` abstract class:
- ✅ Initialization lifecycle
- ✅ Shutdown lifecycle
- ✅ Event filtering (`shouldProcess`)
- ✅ Event handling (`onEvent`)
- ✅ Multiple event processing

### 3. `debug_receiver_test.dart` - Debug Receiver Tests (10 tests)
Tests the built-in `DebugReceiver` implementation:
- ✅ Initialization
- ✅ Shutdown
- ✅ Processing all events (no filtering)
- ✅ Empty event names
- ✅ Empty parameters
- ✅ Complex parameter structures (nested objects, arrays, null values)
- ✅ Special characters in event names
- ✅ Very long event names (1000+ characters)
- ✅ Very large parameter maps (100 keys)
- ✅ Full lifecycle (initialize → events → shutdown)

### 4. `beacon_integration_test.dart` - Integration Tests (10 tests)
Tests real-world usage scenarios:
- ✅ Working with DebugReceiver
- ✅ Default parameter merging
- ✅ Default parameter overriding
- ✅ Custom event filters
- ✅ Multiple receivers with different filters
- ✅ Rapid fire events (100 events)
- ✅ Various data types (strings, ints, doubles, bools, null, lists, maps)
- ✅ Receiver registration order
- ✅ Multiple receiver shutdown
- ✅ Edge case event names (empty, whitespace, emoji, Chinese, newlines, very long)
- ✅ Deeply nested parameter structures

## Running Tests

> **⚠️ Important**: Beacon uses a monorepo structure. You must run tests from the `core/` directory, not from the root.

### From the core directory (recommended)
```bash
cd core
flutter test
```

### Run all tests from root directory
```bash
# Option 1: Change directory first
cd core && flutter test

# Option 2: Run from root with explicit path
(cd core && flutter test)
```

### Run specific test file
```bash
cd core
flutter test test/beacon_test.dart
flutter test test/beacon_receiver_test.dart
flutter test test/debug_receiver_test.dart
flutter test test/beacon_integration_test.dart
```

### Run with coverage
```bash
cd core
flutter test --coverage
```

Coverage report is generated in `core/coverage/lcov.info`

### Why tests must run from `core/`

Beacon is a **monorepo** with multiple independent packages:
- `core/` - Main beacon library (has tests)
- `integrations/beacon_mixpanel/` - Mixpanel integration
- `integrations/beacon_firebase/` - Firebase integration
- `integrations/beacon_amplitude/` - Amplitude integration
- `example/` - Demo app

Each package has its own `pubspec.yaml` and must be tested independently.

## Test Coverage

The test suite provides comprehensive coverage of:

1. **Core functionality**: Singleton pattern, receiver management, event emission
2. **Lifecycle management**: Initialization, shutdown, cleanup
3. **Event filtering**: `shouldProcess` logic, custom filters
4. **Edge cases**: Empty strings, special characters, emoji, very long strings, large data structures
5. **Parameter handling**: Type preservation, null handling, deep nesting
6. **Multiple receivers**: Ordering, filtering, shutdown
7. **Real-world scenarios**: Default params, rapid events, various data types

## Test Patterns

### Mock Receivers
Tests use mock receivers that extend `BeaconReceiver`:

```dart
class MockReceiver extends BeaconReceiver {
  bool wasInitialized = false;
  bool wasShutdown = false;
  List<String> receivedEvents = [];
  List<Map<String, dynamic>> receivedParams = [];
  
  @override
  void initialize() => wasInitialized = true;
  
  @override
  void shutdown() => wasShutdown = true;
  
  @override
  void onEvent(String eventName, Map<String, dynamic> params) {
    receivedEvents.add(eventName);
    receivedParams.add(params);
  }
}
```

### Test Structure
All tests follow a consistent pattern:

```dart
group('ComponentName', () {
  late MockInstance mock;
  
  setUp(() {
    mock = MockInstance();
  });
  
  test('should describe expected behavior', () {
    // Arrange
    // Act
    // Assert
  });
  
  tearDown(() {
    // Clean up
  });
});
```

## Continuous Integration

These tests can be integrated into your CI/CD pipeline:

```yaml
# Example GitHub Actions workflow
- name: Run tests
  run: cd core && flutter test

- name: Generate coverage
  run: cd core && flutter test --coverage

- name: Upload coverage
  uses: codecov/codecov-action@v3
  with:
    files: core/coverage/lcov.info
```

## Adding New Tests

When adding new features:

1. Create test file in `core/test/` with `_test.dart` suffix
2. Import required packages:
   ```dart
   import 'package:beacon/beacon.dart';
   import 'package:flutter_test/flutter_test.dart';
   ```
3. Follow the existing test structure
4. Test both positive and negative cases
5. Include edge cases
6. Run tests to verify: `flutter test`

## Test Quality Checklist

- ✅ Tests are isolated (no dependencies between tests)
- ✅ Tests clean up after themselves (tearDown)
- ✅ Tests have descriptive names
- ✅ Tests cover edge cases
- ✅ Tests verify both success and failure scenarios
- ✅ Tests are fast and deterministic
- ✅ All tests pass consistently

