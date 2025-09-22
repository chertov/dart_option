import 'package:dart_option/dart_option.dart';
import 'package:test/test.dart';

void main() {
  group('Option', () {
    group('constructors', () {
      test('some creates Some with value', () {
        final option = Option.some(42);
        expect(option, isA<Some<int>>());
        expect(option.isSome, isTrue);
        expect(option.isNone, isFalse);
      });

      test('none creates None', () {
        final option = Option<int>.none();
        expect(option, isA<None<int>>());
        expect(option.isSome, isFalse);
        expect(option.isNone, isTrue);
      });
    });

    group('valueOrNull', () {
      test('returns value for Some', () {
        final option = Option.some(42);
        expect(option.valueOrNull, equals(42));
      });

      test('returns null for None', () {
        final option = Option<int>.none();
        expect(option.valueOrNull, isNull);
      });
    });

    group('unwrap', () {
      test('returns value for Some', () {
        final option = Option.some(42);
        expect(option.unwrap(), equals(42));
      });

      test('throws StateError for None', () {
        final option = Option<int>.none();
        expect(() => option.unwrap(), throwsStateError);
      });
    });

    group('unwrapOr', () {
      test('returns value for Some', () {
        final option = Option.some(42);
        expect(option.unwrapOr(0), equals(42));
      });

      test('returns default for None', () {
        final option = Option<int>.none();
        expect(option.unwrapOr(100), equals(100));
      });
    });

    group('unwrapOrElse', () {
      test('returns value for Some', () {
        final option = Option.some(42);
        expect(option.unwrapOrElse(() => 0), equals(42));
      });

      test('returns computed default for None', () {
        final option = Option<int>.none();
        expect(option.unwrapOrElse(() => 100), equals(100));
      });
    });

    group('map', () {
      test('transforms Some value', () {
        final option = Option.some(2);
        final result = option.map((x) => x * 3);
        expect(result, equals(Option.some(6)));
      });

      test('preserves None', () {
        final option = Option<int>.none();
        final result = option.map((x) => x * 3);
        expect(result, equals(Option<int>.none()));
      });
    });

    group('flatMap', () {
      Option<int> square(int x) => Option.some(x * x);
      Option<int> alwaysNone(int x) => Option<int>.none();

      test('chains Some operations', () {
        final option = Option.some(3);
        final result = option.flatMap(square);
        expect(result, equals(Option.some(9)));
      });

      test('short-circuits on None input', () {
        final option = Option<int>.none();
        final result = option.flatMap(square);
        expect(result, equals(Option<int>.none()));
      });

      test('handles None result', () {
        final option = Option.some(3);
        final result = option.flatMap(alwaysNone);
        expect(result, equals(Option<int>.none()));
      });
    });

    group('filter', () {
      test('keeps Some value that satisfies predicate', () {
        final option = Option.some(42);
        final result = option.filter((x) => x > 40);
        expect(result, equals(Option.some(42)));
      });

      test('filters out Some value that does not satisfy predicate', () {
        final option = Option.some(42);
        final result = option.filter((x) => x > 50);
        expect(result, equals(Option<int>.none()));
      });

      test('preserves None', () {
        final option = Option<int>.none();
        final result = option.filter((x) => true);
        expect(result, equals(Option<int>.none()));
      });
    });

    group('or', () {
      test('returns first Some', () {
        final a = Option.some(42);
        final b = Option.some(100);
        expect(a.or(b), equals(Option.some(42)));
      });

      test('returns second when first is None', () {
        final a = Option<int>.none();
        final b = Option.some(100);
        expect(a.or(b), equals(Option.some(100)));
      });

      test('returns None when both are None', () {
        final a = Option<int>.none();
        final b = Option<int>.none();
        expect(a.or(b), equals(Option<int>.none()));
      });
    });

    group('xor', () {
      test('returns Some when exactly one is Some', () {
        final a = Option.some(42);
        final b = Option<int>.none();
        expect(a.xor(b), equals(Option.some(42)));
        expect(b.xor(a), equals(Option.some(42)));
      });

      test('returns None when both are Some', () {
        final a = Option.some(42);
        final b = Option.some(100);
        expect(a.xor(b), equals(Option<int>.none()));
      });

      test('returns None when both are None', () {
        final a = Option<int>.none();
        final b = Option<int>.none();
        expect(a.xor(b), equals(Option<int>.none()));
      });
    });

    group('pattern matching', () {
      test('works with switch expressions', () {
        final some = Option.some(42);
        final none = Option<int>.none();

        final someResult = switch (some) {
          Some(value: var x) => 'Some: $x',
          None() => 'None',
        };

        final noneResult = switch (none) {
          Some(value: var x) => 'Some: $x',
          None() => 'None',
        };

        expect(someResult, equals('Some: 42'));
        expect(noneResult, equals('None'));
      });

      test('works with nested Options', () {
        final nested = Option.some(Option.some(42));
        final result = switch (nested) {
          Some(value: Some(value: var x)) => 'Nested: $x',
          Some(value: None()) => 'Some(None)',
          None() => 'None',
        };
        expect(result, equals('Nested: 42'));
      });
    });

    group('equality', () {
      test('Some values are equal if their values are equal', () {
        final a = Option.some(42);
        final b = Option.some(42);
        final c = Option.some(100);

        expect(a, equals(b));
        expect(a, isNot(equals(c)));
      });

      test('None values are equal', () {
        final a = Option<int>.none();
        final b = Option<int>.none();

        expect(a, equals(b));
      });

      test('Some and None are not equal', () {
        final some = Option.some(42);
        final none = Option<int>.none();

        expect(some, isNot(equals(none)));
      });
    });

    group('toString', () {
      test('Some displays value', () {
        final option = Option.some(42);
        expect(option.toString(), equals('Some(42)'));
      });

      test('None displays None', () {
        final option = Option<int>.none();
        expect(option.toString(), equals('None'));
      });
    });
  });

  group('Extensions', () {
    group('NullableToOption', () {
      test('converts non-null to Some', () {
        String? value = 'hello';
        expect(value.toOption(), equals(Option.some('hello')));
      });

      test('converts null to None', () {
        String? value;
        expect(value.toOption(), equals(Option<String>.none()));
      });
    });

    group('ListOptionExtension', () {
      test('get returns Some for valid index', () {
        final list = [1, 2, 3];
        expect(list.get(1), equals(Option.some(2)));
      });

      test('get returns None for invalid index', () {
        final list = [1, 2, 3];
        expect(list.get(5), equals(Option<int>.none()));
        expect(list.get(-1), equals(Option<int>.none()));
      });

      test('firstOption returns Some for non-empty list', () {
        final list = [1, 2, 3];
        expect(list.firstOption(), equals(Option.some(1)));
      });

      test('firstOption returns None for empty list', () {
        final list = <int>[];
        expect(list.firstOption(), equals(Option<int>.none()));
      });
    });

    group('StringOptionExtension', () {
      test('parseInt parses valid integer', () {
        expect('42'.parseInt(), equals(Option.some(42)));
        expect('-123'.parseInt(), equals(Option.some(-123)));
      });

      test('parseInt returns None for invalid integer', () {
        expect('abc'.parseInt(), equals(Option<int>.none()));
        expect('12.34'.parseInt(), equals(Option<int>.none()));
      });

      test('parseDouble parses valid double', () {
        expect('3.14'.parseDouble(), equals(Option.some(3.14)));
        expect('42'.parseDouble(), equals(Option.some(42.0)));
      });

      test('parseDouble returns None for invalid double', () {
        expect('abc'.parseDouble(), equals(Option<double>.none()));
      });
    });

    group('IterableOptionExtension', () {
      test('filterSome extracts Some values', () {
        final options = [
          Option.some(1),
          Option<int>.none(),
          Option.some(3),
          Option<int>.none(),
          Option.some(5),
        ];
        expect(options.filterSome(), equals([1, 3, 5]));
      });

      test('sequence collects all Some values', () {
        final allSome = [Option.some(1), Option.some(2), Option.some(3)];
        final result = allSome.sequence();
        expect(result.isSome, isTrue);
        expect(result.unwrap(), equals([1, 2, 3]));
      });

      test('sequence returns None if any is None', () {
        final hasNone = [Option.some(1), Option<int>.none(), Option.some(3)];
        expect(hasNone.sequence(), equals(Option<List<int>>.none()));
      });
    });
  });
}
