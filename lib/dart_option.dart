/// A Rust-like Option type for Dart with full pattern matching support.
///
/// This library provides [Option], [Some], and [None] types for safe null handling,
/// similar to Rust's Option enum. Supports Dart 3.0+ pattern matching.
///
/// Example:
/// ```dart
/// import 'package:dart_option/dart_option.dart';
///
/// Option<int> divide(int a, int b) {
///   if (b == 0) return Option.none();
///   return Option.some(a ~/ b);
/// }
///
/// final result = divide(10, 2);
/// switch (result) {
///   case Some(value: var x):
///     print('Result: $x');
///   case None():
///     print('Division by zero');
/// }
/// ```
library dart_option;

export 'src/option.dart';
export 'src/extensions.dart';
