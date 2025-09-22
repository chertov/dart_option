import 'package:meta/meta.dart';

/// A Rust-like Option type that represents an optional value.
///
/// Every [Option] is either [Some] and contains a value, or [None] and does not.
/// This type is designed to work seamlessly with Dart's pattern matching.
///
/// Example:
/// ```dart
/// Option<String> getName(bool hasName) {
///   return hasName ? Option.some('Alice') : Option.none();
/// }
///
/// final name = getName(true);
/// switch (name) {
///   case Some(value: var n):
///     print('Hello, $n!');
///   case None():
///     print('Hello, stranger!');
/// }
/// ```
@immutable
sealed class Option<T> {
  const Option._();

  /// Creates an [Option] that contains a value.
  ///
  /// Example:
  /// ```dart
  /// final option = Option.some(42);
  /// ```
  factory Option.some(T value) = Some<T>;

  /// Creates an [Option] that contains no value.
  ///
  /// Example:
  /// ```dart
  /// final option = Option<String>.none();
  /// ```
  factory Option.none() = None<T>;

  /// Returns `true` if the option is a [Some] value.
  bool get isSome => this is Some<T>;

  /// Returns `true` if the option is a [None] value.
  bool get isNone => this is None<T>;

  /// Returns the contained value if [Some], or `null` if [None].
  ///
  /// Example:
  /// ```dart
  /// final some = Option.some(42);
  /// final none = Option<int>.none();
  ///
  /// print(some.valueOrNull); // 42
  /// print(none.valueOrNull); // null
  /// ```
  T? get valueOrNull {
    return switch (this) {
      Some(value: var v) => v,
      None() => null,
    };
  }

  /// Returns the contained value.
  ///
  /// Throws [StateError] if the value is [None].
  ///
  /// Example:
  /// ```dart
  /// final some = Option.some(42);
  /// print(some.unwrap()); // 42
  ///
  /// final none = Option<int>.none();
  /// print(none.unwrap()); // throws StateError
  /// ```
  T unwrap() {
    return switch (this) {
      Some(value: var v) => v,
      None() => throw StateError('Called unwrap on None'),
    };
  }

  /// Returns the contained value or a default.
  ///
  /// Example:
  /// ```dart
  /// final some = Option.some(42);
  /// final none = Option<int>.none();
  ///
  /// print(some.unwrapOr(0)); // 42
  /// print(none.unwrapOr(0)); // 0
  /// ```
  T unwrapOr(T defaultValue) {
    return switch (this) {
      Some(value: var v) => v,
      None() => defaultValue,
    };
  }

  /// Returns the contained value or computes it from a function.
  ///
  /// Example:
  /// ```dart
  /// final some = Option.some(42);
  /// final none = Option<int>.none();
  ///
  /// print(some.unwrapOrElse(() => 0)); // 42
  /// print(none.unwrapOrElse(() => 0)); // 0
  /// ```
  T unwrapOrElse(T Function() defaultValue) {
    return switch (this) {
      Some(value: var v) => v,
      None() => defaultValue(),
    };
  }

  /// Maps an [Option<T>] to [Option<U>] by applying a function to the contained value.
  ///
  /// Example:
  /// ```dart
  /// final some = Option.some(2);
  /// final none = Option<int>.none();
  ///
  /// final doubled = some.map((x) => x * 2);    // Some(4)
  /// final noneResult = none.map((x) => x * 2); // None
  /// ```
  Option<U> map<U>(U Function(T) fn) {
    return switch (this) {
      Some(value: var v) => Option.some(fn(v)),
      None() => Option<U>.none(),
    };
  }

  /// Returns [None] if the option is [None], otherwise calls [fn] with the
  /// wrapped value and returns the result.
  ///
  /// Example:
  /// ```dart
  /// Option<int> square(int x) => Option.some(x * x);
  ///
  /// final some = Option.some(2);
  /// final none = Option<int>.none();
  ///
  /// final result1 = some.flatMap(square); // Some(4)
  /// final result2 = none.flatMap(square); // None
  /// ```
  Option<U> flatMap<U>(Option<U> Function(T) fn) {
    return switch (this) {
      Some(value: var v) => fn(v),
      None() => Option<U>.none(),
    };
  }

  /// Returns the option if it contains a value, otherwise returns [other].
  ///
  /// Example:
  /// ```dart
  /// final x = Option<int>.none();
  /// final y = Option.some(100);
  ///
  /// print(x.or(y)); // Some(100)
  /// print(y.or(x)); // Some(100)
  /// ```
  Option<T> or(Option<T> other) {
    return switch (this) {
      Some() => this,
      None() => other,
    };
  }

  /// Returns the option if it contains a value, otherwise calls [fn] and returns the result.
  ///
  /// Example:
  /// ```dart
  /// final x = Option<int>.none();
  /// final result = x.orElse(() => Option.some(42)); // Some(42)
  /// ```
  Option<T> orElse(Option<T> Function() fn) {
    return switch (this) {
      Some() => this,
      None() => fn(),
    };
  }

  /// Returns [Some] if exactly one of `this` and [other] is [Some], otherwise returns [None].
  ///
  /// Example:
  /// ```dart
  /// final x = Option.some(2);
  /// final y = Option<int>.none();
  ///
  /// print(x.xor(y)); // Some(2)
  /// print(x.xor(x)); // None
  /// ```
  Option<T> xor(Option<T> other) {
    return switch ((this, other)) {
      (Some(), None()) => this,
      (None(), Some()) => other,
      _ => Option<T>.none(),
    };
  }

  /// Returns [Some] if the option is [Some] and the value satisfies the predicate.
  ///
  /// Example:
  /// ```dart
  /// final some = Option.some(4);
  /// final filtered = some.filter((x) => x > 2); // Some(4)
  /// final filtered2 = some.filter((x) => x > 5); // None
  /// ```
  Option<T> filter(bool Function(T) predicate) {
    return switch (this) {
      Some(value: var v) when predicate(v) => this,
      _ => Option<T>.none(),
    };
  }

  /// Converts from [Option<T>] to [Option<Option<T>>].
  ///
  /// Example:
  /// ```dart
  /// final x = Option.some(2);
  /// final y = Option<int>.none();
  ///
  /// print(x.transpose()); // Some(Some(2))
  /// print(y.transpose()); // None
  /// ```
  Option<Option<T>> transpose() {
    return switch (this) {
      Some(value: var v) => Option.some(Option.some(v)),
      None() => Option<Option<T>>.none(),
    };
  }

  @override
  String toString() {
    return switch (this) {
      Some(value: var v) => 'Some($v)',
      None() => 'None',
    };
  }

  @override
  bool operator ==(Object other) {
    return switch ((this, other)) {
      (Some(value: var a), Some(value: var b)) => a == b,
      (None(), None()) => true,
      _ => false,
    };
  }

  @override
  int get hashCode {
    return switch (this) {
      Some(value: var v) => v.hashCode,
      None() => 0,
    };
  }
}

/// An [Option] that contains a value.
@immutable
final class Some<T> extends Option<T> {
  /// The contained value.
  final T value;

  /// Creates a [Some] with the given value.
  const Some(this.value) : super._();
}

/// An [Option] that contains no value.
@immutable
final class None<T> extends Option<T> {
  /// Creates a [None].
  const None() : super._();
}
