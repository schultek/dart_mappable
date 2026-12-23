import 'package:dart_mappable/dart_mappable.dart';
import 'package:test/test.dart';

part 'private_constructor_test.mapper.dart';

@MappableClass()
class Item with ItemMappable {
  const Item({required this.name}) : count = null;

  @MappableConstructor()
  const Item._({required this.name, required this.count});

  final String name;
  final int? count;
}

void main() {
  group('private constructor', () {
    test('decodes and copies with the annotated private constructor', () {
      var item = ItemMapper.fromMap({'name': 'a', 'count': 2});
      expect(item.name, equals('a'));
      expect(item.count, equals(2));

      expect(item.toMap(), equals({'name': 'a', 'count': 2}));

      var copy = item.copyWith(count: 3);
      expect(copy.name, equals('a'));
      expect(copy.count, equals(3));
    });
  });
}
