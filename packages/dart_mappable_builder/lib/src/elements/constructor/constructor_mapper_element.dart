import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

import '../../utils.dart';

class ConstructorMapperElement {
  const ConstructorMapperElement(this.element, this.node);

  final ConstructorElement? element;
  final AstNode? node;

  static Future<ConstructorMapperElement> fromClass(
    ClassElement element, {
    bool allowPrivate = true,
  }) async {
    var constructor = getConstructorFor(element, allowPrivate: allowPrivate);
    return ConstructorMapperElement.from(constructor);
  }

  static Future<ConstructorMapperElement> from(
    ConstructorElement? constructor,
  ) async {
    var node = await constructor?.getResolvedNode();
    return ConstructorMapperElement(constructor, node);
  }
}

/// Returns the constructor used to create instances of [element].
///
/// A private constructor is only used when it is annotated with
/// `@MappableConstructor()` and [allowPrivate] is true, which callers set
/// when the generated code lives in the library of [element].
ConstructorElement? getConstructorFor(
  ClassElement element, {
  bool allowPrivate = true,
}) {
  var annotated =
      element.constructors
          .where((c) => allowPrivate || !c.isPrivate)
          .where(constructorChecker.hasAnnotationOf)
          .firstOrNull;
  var constructors = element.constructors.where((c) => !c.isPrivate);
  return annotated ??
      constructors.where((c) => c.isPrimary).firstOrNull ??
      constructors.where((c) => !classChecker.hasAnnotationOf(c)).firstOrNull;
}
