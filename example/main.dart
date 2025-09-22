// ignore_for_file: avoid_print

import 'package:dart_option/dart_option.dart';

void main() {
  print('🦀 Rust-like Option Type for Dart Demo\n');

  // Basic usage
  basicUsageDemo();

  // Pattern matching
  patternMatchingDemo();

  // Nested Options (Option<Option<T>>)
  nestedOptionsDemo();

  // Functional operations
  functionalOperationsDemo();

  // Extension methods
  extensionMethodsDemo();

  // Real-world examples
  realWorldExamples();
}

void basicUsageDemo() {
  print('=== Basic Usage ===');

  // Creating Options
  final some = Option.some(42);
  final none = Option<int>.none();

  print('Some: $some');
  print('None: $none');
  print('some.isSome: ${some.isSome}');
  print('none.isNone: ${none.isNone}');
  print('');
}

void patternMatchingDemo() {
  print('=== Pattern Matching (like Rust match) ===');

  final values = [
    Option.some(42),
    Option<int>.none(),
    Option.some(0),
    Option.some(-10),
  ];

  for (final value in values) {
    final result = switch (value) {
      Some(value: var x) when x > 0 => 'Positive: $x',
      Some(value: var x) when x < 0 => 'Negative: $x',
      Some(value: 0) => 'Zero',
      Some(value: var x) => 'Other value: $x',
      None() => 'No value',
    };
    print('$value -> $result');
  }
  print('');
}

void nestedOptionsDemo() {
  print('=== Nested Options (Option<Option<T>>) ===');

  // This is equivalent to Rust's Option<Option<bool>>
  final examples = [
    Option<Option<bool>>.none(),                    // None
    Option.some(Option<bool>.none()),               // Some(None)
    Option.some(Option.some(true)),                 // Some(Some(true))
    Option.some(Option.some(false)),                // Some(Some(false))
  ];

  for (final example in examples) {
    final result = switch (example) {
      None() => 'None - no value at all',
      Some(value: None()) => 'Some(None) - outer value exists, inner is missing',
      Some(value: Some(value: true)) => 'Some(Some(true)) - full value: true',
      Some(value: Some(value: false)) => 'Some(Some(false)) - full value: false',
    };
    print('$example -> $result');
  }
  print('');
}

void functionalOperationsDemo() {
  print('=== Functional Operations ===');

  final numbers = [
    Option.some(2),
    Option<int>.none(),
    Option.some(5),
  ];

  print('Original: $numbers');

  // Map operation
  final doubled = numbers.map((opt) => opt.map((x) => x * 2)).toList();
  print('Doubled: $doubled');

  // FlatMap operation
  Option<int> safeDivide(int x) => x != 0 ? Option.some(100 ~/ x) : Option<int>.none();
  final divided = numbers.map((opt) => opt.flatMap(safeDivide)).toList();
  print('100 divided by each: $divided');

  // Filter operation
  final positive = numbers.map((opt) => opt.filter((x) => x > 0)).toList();
  print('Positive only: $positive');
  print('');
}

void extensionMethodsDemo() {
  print('=== Extension Methods ===');

  // Nullable to Option
  String? nullable = 'Hello';
  String? nullValue;
  print('nullable.toOption(): ${nullable.toOption()}');
  print('nullValue.toOption(): ${nullValue.toOption()}');

  // List extensions
  final list = [1, 2, 3];
  print('list.get(1): ${list.get(1)}');
  print('list.get(10): ${list.get(10)}');
  print('list.firstOption(): ${list.firstOption()}');

  // String parsing
  print("'42'.parseInt(): ${'42'.parseInt()}");
  print("'abc'.parseInt(): ${'abc'.parseInt()}");
  print("'3.14'.parseDouble(): ${'3.14'.parseDouble()}");

  // Iterable operations
  final options = [Option.some(1), Option<int>.none(), Option.some(3)];
  print('options.filterSome(): ${options.filterSome()}');
  print('options.sequence(): ${options.sequence()}');
  print('');
}

void realWorldExamples() {
  print('=== Real-World Examples ===');

  Option<double> safeDivision(int a, int b) {
    return b != 0 ? Option.some(a / b) : Option<double>.none();
  }

  // Safe division
  print('Safe Division:');
  for (final (a, b) in [(10, 2), (10, 0), (15, 3)]) {
    final result = safeDivision(a, b);
    final message = switch (result) {
      Some(value: var x) => '$a ÷ $b = $x',
      None() => '$a ÷ $b = division by zero!',
    };
    print('  $message');
  }

  // User profile with optional fields
  print('\nUser Profiles:');
  final users = [
    UserProfile('Alice', age: 25, email: 'alice@example.com'),
    UserProfile('Bob', age: null, email: 'bob@example.com'),
    UserProfile('Charlie', age: 30, email: null),
    UserProfile('Diana', age: null, email: null),
  ];

  for (final user in users) {
    print('  ${formatUserProfile(user)}');
  }

  // Configuration parsing
  print('\nConfiguration Parsing:');
  final configs = ['42', 'invalid', '100'];
  for (final config in configs) {
    final parsed = parseConfig(config);
    final message = switch (parsed) {
      Some(value: var port) => 'Server port: $port',
      None() => 'Invalid configuration: $config',
    };
    print('  $message');
  }
}

// Helper functions for examples

class UserProfile {
  final String name;
  final Option<int> age;
  final Option<String> email;

  UserProfile(this.name, {int? age, String? email})
      : age = age.toOption(),
        email = email.toOption();
}

String formatUserProfile(UserProfile user) {
  final ageStr = user.age.map((age) => ', age $age').unwrapOr('');
  final emailStr = user.email.map((email) => ', email: $email').unwrapOr('');
  return '${user.name}$ageStr$emailStr';
}

Option<int> parseConfig(String config) {
  return config.parseInt().filter((port) => port > 0 && port < 65536);
}
