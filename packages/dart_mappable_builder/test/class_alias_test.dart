import 'package:build_test/build_test.dart';
import 'package:test/test.dart';

import 'utils/test_mappable.dart';

void main() {
  test('an annotated typedef preserves the original class mapper', () async {
    await testMappable(
      singleModel('''
        @MappableClass(generateMethods: GenerateMethods.equals)
        class Animal with AnimalMappable {}

        @MappableClass(generateMethods: GenerateMethods.equals)
        typedef Cat = Animal;
      '''),
      outputs: {
        'model': decodedMatches(
          allOf(
            contains('class AnimalMapper extends ClassMapperBase<Animal>'),
            contains('mixin AnimalMappable'),
            contains('class CatMapper extends ClassMapperBase<Animal>'),
            contains('extension CatMapperExtension on Animal'),
          ),
        ),
      },
    );
  });

  test(
    'a field of an unannotated class still links its typedef mapper',
    () async {
      await testMappable(
        singleModel('''
        class Animal {}

        @MappableClass()
        typedef Cat = Animal;

        @MappableClass()
        class Owner with OwnerMappable {
          final Animal animal;

          Owner(this.animal);
        }
      '''),
        outputs: {
          'model': decodedMatches(contains('CatMapper.ensureInitialized();')),
        },
      );
    },
  );
}
