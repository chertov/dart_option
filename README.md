# dart_option 🦀

A Rust-like `Option` type for Dart with full pattern matching support. Provides safe null handling with `Some` and `None` variants, designed to work seamlessly with Dart 3.0+ pattern matching.

## Features ✨

- 🦀 **Rust-inspired**: Direct port of Rust's `Option<T>` enum
- 🎯 **Type-safe**: Eliminates null pointer exceptions at compile time
- 🔍 **Pattern matching**: Full support for Dart 3.0+ pattern matching syntax
- 🚀 **Zero-cost**: No runtime overhead compared to nullable types
- 📦 **Nested support**: Works with `Option<Option<T>>` like Rust
- 🔧 **Rich API**: Functional operations like `map`, `flatMap`, `filter`, etc.
- 🎨 **Extensions**: Convenient extension methods for common types

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  dart_option: ^1.0.0
```

Then run:
```bash
dart pub get
```

## Quick Start

```dart
import 'package:dart_option/dart_option.dart';

// Create Options
final some = Option.some(42);
final none = Option<int>.none();

// Pattern matching (like Rust match!)
final result = switch (some) {
  Some(value: var x) => 'Found: $x',
  None() => 'Not found',
};

print(result); // "Found: 42"
```

## Why Option over nullable types?

| Nullable (`int?`) | Option (`Option<int>`) |
|-------------------|------------------------|
| `null` can be forgotten | Must handle `None` explicitly |
| No functional operations | Rich functional API |
| Limited pattern matching | Full pattern matching support |
| Implicit nullability | Explicit optionality |

## Usage Examples

### Basic Operations

```dart
import 'package:dart_option/dart_option.dart';

void main() {
  // Creating Options
  final some = Option.some('Hello');
  final none = Option<String>.none();
  
  // Checking values
  print(some.isSome); // true
  print(none.isNone); // true
  
  // Safe extraction
  print(some.valueOrNull); // "Hello"
  print(none.valueOrNull); // null
  
  // With defaults
  print(some.unwrapOr('default')); // "Hello"
  print(none.unwrapOr('default')); // "default"
}
```

### Pattern Matching (Rust-like match)

```dart
// Just like Rust's match expressions!
String processValue(Option<int> opt) {
  return switch (opt) {
    Some(value: var x) when x > 0 => 'Positive: $x',
    Some(value: var x) when x < 0 => 'Negative: $x', 
    Some(value: 0) => 'Zero',
    None() => 'No value',
  };
}

// Nested Options (Option<Option<T>>)
String processNested(Option<Option<bool>> opt) {
  return switch (opt) {
    None() => 'No value at all',
    Some(value: None()) => 'Outer value exists, inner missing',
    Some(value: Some(value: true)) => 'Nested true',
    Some(value: Some(value: false)) => 'Nested false',
  };
}
```

### Functional Operations

```dart
// Map: transform the value if present
final doubled = Option.some(21).map((x) => x * 2); // Some(42)
final noneDoubled = Option<int>.none().map((x) => x * 2); // None

// FlatMap: chain operations that return Options  
Option<int> safeDivide(int x) => 
    x != 0 ? Option.some(100 ~/ x) : Option.none();

final result = Option.some(5).flatMap(safeDivide); // Some(20)
final divByZero = Option.some(0).flatMap(safeDivide); // None

// Filter: keep value only if predicate matches
final positive = Option.some(-5).filter((x) => x > 0); // None
final valid = Option.some(10).filter((x) => x > 0); // Some(10)

// Combine Options
final a = Option.some(1);
final b = Option.some(2);
final none = Option<int>.none();

print(a.or(b)); // Some(1) - first Some wins
print(none.or(b)); // Some(2) - fallback to second
print(a.xor(b)); // None - both are Some
print(a.xor(none)); // Some(1) - exactly one is Some
```

### Extension Methods

```dart
// Nullable to Option
String? nullable = getValue();
Option<String> opt = nullable.toOption();

// Safe list access
final list = [1, 2, 3];
final second = list.get(1); // Some(2)
final invalid = list.get(10); // None

// Safe parsing
final number = '42'.parseInt(); // Some(42)
final invalid = 'abc'.parseInt(); // None
final pi = '3.14'.parseDouble(); // Some(3.14)

// Filter multiple Options
final options = [Option.some(1), Option.none(), Option.some(3)];
final values = options.filterSome(); // [1, 3]
final all = options.sequence(); // None (because one is None)
```

### Real-World Example

```dart
class User {
  final String name;
  final Option<String> email;
  final Option<int> age;
  
  User(this.name, {String? email, int? age})
    : email = email.toOption(),
      age = age.toOption();
}

String formatUser(User user) {
  return switch ((user.email, user.age)) {
    (Some(value: var email), Some(value: var age)) => 
        '${user.name} <$email> (age $age)',
    (Some(value: var email), None()) => 
        '${user.name} <$email>',
    (None(), Some(value: var age)) => 
        '${user.name} (age $age)',
    (None(), None()) => 
        user.name,
  };
}

// Usage
final users = [
  User('Alice', email: 'alice@example.com', age: 25),
  User('Bob', email: 'bob@example.com'),
  User('Charlie', age: 30),
  User('Diana'),
];

for (final user in users) {
  print(formatUser(user));
}
```

## API Reference

### Core Types

#### `Option<T>`
The main sealed class representing an optional value.

**Constructors:**
- `Option.some(T value)` - Creates a Some containing a value
- `Option.none()` - Creates a None (no value)

**Properties:**
- `bool get isSome` - True if this is a Some
- `bool get isNone` - True if this is a None
- `T? get valueOrNull` - Returns the value or null

**Methods:**
- `T unwrap()` - Returns the value or throws
- `T unwrapOr(T defaultValue)` - Returns the value or default
- `T unwrapOrElse(T Function() fn)` - Returns the value or computed default
- `Option<U> map<U>(U Function(T) fn)` - Transform the value
- `Option<U> flatMap<U>(Option<U> Function(T) fn)` - Chain operations
- `Option<T> filter(bool Function(T) predicate)` - Keep if predicate matches
- `Option<T> or(Option<T> other)` - Return this or other
- `Option<T> orElse(Option<T> Function() fn)` - Return this or computed other
- `Option<T> xor(Option<T> other)` - Exclusive or

#### `Some<T> extends Option<T>`
Contains a value.

#### `None<T> extends Option<T>`
Contains no value.

### Extensions

#### `NullableToOption<T> on T?`
- `Option<T> toOption()` - Convert nullable to Option

#### `ListOptionExtension<T> on List<T>`
- `Option<T> get(int index)` - Safe element access
- `Option<T> firstOption()` - Safe first element
- `Option<T> lastOption()` - Safe last element

#### `StringOptionExtension on String`
- `Option<int> parseInt()` - Safe integer parsing
- `Option<double> parseDouble()` - Safe double parsing
- `Option<String> toOptionIfNotEmpty()` - None if empty

#### `IterableOptionExtension<T> on Iterable<Option<T>>`
- `List<T> filterSome()` - Extract all Some values
- `Option<List<T>> sequence()` - All or nothing collection

## Comparison with Rust

| Rust | Dart |
|------|------|
| `Option<T>` | `Option<T>` |
| `Some(value)` | `Option.some(value)` |
| `None` | `Option.none()` |
| `option.is_some()` | `option.isSome` |
| `option.is_none()` | `option.isNone` |
| `option.unwrap()` | `option.unwrap()` |
| `option.unwrap_or(default)` | `option.unwrapOr(default)` |
| `option.map(f)` | `option.map(f)` |
| `option.and_then(f)` | `option.flatMap(f)` |
| `option.filter(predicate)` | `option.filter(predicate)` |
| `option.or(other)` | `option.or(other)` |
| `match option { ... }` | `switch (option) { ... }` |

## Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for a detailed list of changes.