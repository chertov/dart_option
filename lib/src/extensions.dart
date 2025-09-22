import 'option.dart';

/// Extension methods for nullable types to work with [Option].
extension NullableToOption<T extends Object> on T? {
  /// Converts a nullable value to an [Option].
  ///
  /// Returns [Some] if the value is not null, [None] otherwise.
  ///
  /// Example:
  /// ```dart
  /// String? nullable = 'hello';
  /// Option<String> option = nullable.toOption(); // Some('hello')
  ///
  /// String? nullValue = null;
  /// Option<String> none = nullValue.toOption(); // None
  /// ```
  Option<T> toOption() {
    final self = this;
    return self != null ? Option.some(self) : Option<T>.none();
  }
}

/// Extension methods for [Iterable] to work with [Option].
extension IterableOptionExtension<T> on Iterable<Option<T>> {
  /// Filters out [None] values and extracts values from [Some] instances.
  ///
  /// Example:
  /// ```dart
  /// final options = [Option.some(1), Option.none(), Option.some(3)];
  /// final values = options.filterSome(); // [1, 3]
  /// ```
  List<T> filterSome() {
    return [
      for (final option in this)
        if (option case Some(value: var value)) value,
    ];
  }

  /// Returns the first [Some] value, or [None] if all are [None].
  ///
  /// Example:
  /// ```dart
  /// final options = [Option.none(), Option.some(42), Option.some(100)];
  /// final first = options.firstSome(); // Some(42)
  /// ```
  Option<T> firstSome() {
    for (final option in this) {
      if (option case Some()) {
        return option;
      }
    }
    return Option<T>.none();
  }

  /// Collects all [Some] values into a [List], or returns [None] if any element is [None].
  ///
  /// Example:
  /// ```dart
  /// final allSome = [Option.some(1), Option.some(2), Option.some(3)];
  /// final result1 = allSome.sequence(); // Some([1, 2, 3])
  ///
  /// final hasNone = [Option.some(1), Option.none(), Option.some(3)];
  /// final result2 = hasNone.sequence(); // None
  /// ```
  Option<List<T>> sequence() {
    final result = <T>[];
    for (final option in this) {
      switch (option) {
        case Some(value: var value):
          result.add(value);
        case None():
          return Option<List<T>>.none();
      }
    }
    return Option.some(result);
  }
}

/// Extension methods for [List] to work with [Option].
extension ListOptionExtension<T> on List<T> {
  /// Safely gets an element at the given index.
  ///
  /// Returns [Some] with the element if the index is valid, [None] otherwise.
  ///
  /// Example:
  /// ```dart
  /// final list = [1, 2, 3];
  /// final some = list.get(1); // Some(2)
  /// final none = list.get(5); // None
  /// ```
  Option<T> get(int index) {
    if (index >= 0 && index < length) {
      return Option.some(this[index]);
    }
    return Option<T>.none();
  }

  /// Gets the first element of the list.
  ///
  /// Returns [Some] with the first element if the list is not empty, [None] otherwise.
  ///
  /// Example:
  /// ```dart
  /// final list = [1, 2, 3];
  /// final first = list.firstOption(); // Some(1)
  ///
  /// final empty = <int>[];
  /// final none = empty.firstOption(); // None
  /// ```
  Option<T> firstOption() {
    return isEmpty ? Option<T>.none() : Option.some(first);
  }

  /// Gets the last element of the list.
  ///
  /// Returns [Some] with the last element if the list is not empty, [None] otherwise.
  ///
  /// Example:
  /// ```dart
  /// final list = [1, 2, 3];
  /// final last = list.lastOption(); // Some(3)
  ///
  /// final empty = <int>[];
  /// final none = empty.lastOption(); // None
  /// ```
  Option<T> lastOption() {
    return isEmpty ? Option<T>.none() : Option.some(last);
  }
}

/// Extension methods for [Map] to work with [Option].
extension MapOptionExtension<K, V> on Map<K, V> {
  /// Safely gets a value for the given key.
  ///
  /// Returns [Some] with the value if the key exists, [None] otherwise.
  ///
  /// Example:
  /// ```dart
  /// final map = {'a': 1, 'b': 2};
  /// final some = map.getOption('a'); // Some(1)
  /// final none = map.getOption('c'); // None
  /// ```
  Option<V> getOption(K key) {
    final value = this[key];
    return value != null ? Option.some(value) : Option<V>.none();
  }
}

/// Extension methods for [String] to work with [Option].
extension StringOptionExtension on String {
  /// Converts an empty string to [None], non-empty string to [Some].
  ///
  /// Example:
  /// ```dart
  /// final nonEmpty = 'hello'.toOptionIfNotEmpty(); // Some('hello')
  /// final empty = ''.toOptionIfNotEmpty(); // None
  /// ```
  Option<String> toOptionIfNotEmpty() {
    return isEmpty ? Option<String>.none() : Option.some(this);
  }

  /// Parses the string as an integer.
  ///
  /// Returns [Some] with the integer if parsing succeeds, [None] otherwise.
  ///
  /// Example:
  /// ```dart
  /// final valid = '42'.parseInt(); // Some(42)
  /// final invalid = 'abc'.parseInt(); // None
  /// ```
  Option<int> parseInt() {
    final parsed = int.tryParse(this);
    return parsed != null ? Option.some(parsed) : Option<int>.none();
  }

  /// Parses the string as a double.
  ///
  /// Returns [Some] with the double if parsing succeeds, [None] otherwise.
  ///
  /// Example:
  /// ```dart
  /// final valid = '3.14'.parseDouble(); // Some(3.14)
  /// final invalid = 'abc'.parseDouble(); // None
  /// ```
  Option<double> parseDouble() {
    final parsed = double.tryParse(this);
    return parsed != null ? Option.some(parsed) : Option<double>.none();
  }
}
