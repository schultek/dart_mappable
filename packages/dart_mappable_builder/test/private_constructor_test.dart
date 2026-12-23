import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:dart_mappable_builder/src/builders/mappable_builder.dart';
import 'package:test/test.dart';

Future<String> generateMapper(
  String source, {
  Map<String, String> otherSources = const {},
}) async {
  final reader = TestReaderWriter(rootPackage: 'models');
  await reader.testing.loadIsolateSources();
  await testBuilder(MappableBuilder(BuilderOptions({})), {
    'models|lib/model.dart': source,
    for (var e in otherSources.entries) 'models|lib/${e.key}.dart': e.value,
  }, readerWriter: reader);
  return reader.testing.readString(
    AssetId(
      'models',
      '.dart_tool/build/generated/models/lib/model.mapper.dart',
    ),
  );
}

void main() {
  group('private constructor', () {
    test(
      'uses a private constructor annotated with MappableConstructor',
      () async {
        var output = await generateMapper('''
import 'package:dart_mappable/dart_mappable.dart';

part 'model.mapper.dart';

@MappableClass()
class Model with ModelMappable {
  const Model({required this.a}) : b = null;

  @MappableConstructor()
  const Model._({required this.a, required this.b});

  final String a;
  final int? b;
}
''');

        expect(
          output,
          contains('return Model._(a: data.dec(_f\$a), b: data.dec(_f\$b));'),
        );
        expect(output, contains('Model \$make(CopyWithData data) => Model._('));
        expect(output, isNot(contains('mode: FieldMode.member')));
      },
    );

    test('ignores a private constructor without the annotation', () async {
      var output = await generateMapper('''
import 'package:dart_mappable/dart_mappable.dart';

part 'model.mapper.dart';

@MappableClass()
class Model with ModelMappable {
  const Model({required this.a}) : b = null;

  const Model._({required this.a, required this.b});

  final String a;
  final int? b;
}
''');

      expect(output, contains('return Model(a: data.dec(_f\$a));'));
      expect(output, contains('Model \$make(CopyWithData data) => Model('));
      expect(output, isNot(contains('Model._(')));
    });

    test('ignores a private constructor of an aliased class in another '
        'library', () async {
      var output = await generateMapper(
        '''
import 'package:dart_mappable/dart_mappable.dart';

import 'other.dart';

part 'model.mapper.dart';

@MappableClass()
typedef Model = Other;
''',
        otherSources: {
          'other': '''
import 'package:dart_mappable/dart_mappable.dart';

class Other {
  const Other({required this.a}) : b = null;

  @MappableConstructor()
  const Other._({required this.a, required this.b});

  final String a;
  final int? b;
}
''',
        },
      );

      expect(
        output,
        contains(RegExp(r'return (Model|Other)\(a: data\.dec\(_f\$a\)\);')),
      );
      expect(output, isNot(contains('Model._(')));
      expect(output, isNot(contains('Other._(')));
    });
  });
}
