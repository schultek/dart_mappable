final _splitter = RegExp(r'[ ./_\-\\]+|(?<=[a-z])(?=[A-Z])');
final _customCase = RegExp(r'^custom\(([luc][luc]?)?,(.?)\)$');

/// Used to transform fields to a specific case style.
///
/// {@category Configuration}
class CaseStyle {
  const CaseStyle({this.head, this.tail, this.separator = ''});

  /// Transforms the first word of a field name
  final TextTransform? head;

  /// Transforms all words but the first - or all words if [head] is null - of a field name
  final TextTransform? tail;

  /// The separator used between each word of a field name
  /// Can be an empty [String]
  final String separator;

  /// Transforms a [String] to a [CaseStyle]
  static CaseStyle? fromString(String? value) {
    if (value == null || value == none || value == unmodified) {
      return null;
    } else {
      switch (value) {
        case 'camelCase':
          return camelCase;
        case 'pascalCase':
          return pascalCase;
        case 'snakeCase':
          return snakeCase;
        case 'paramCase':
          return paramCase;
        case 'lowerCase':
          return lowerCase;
        case 'upperCase':
          return upperCase;
      }
      if (value.startsWith('custom')) {
        var match = _customCase.firstMatch(value);
        if (match == null || match.groupCount != 2) {
          throw FormatException(
            "Cannot parse custom caseStyle expression '$value'",
          );
        }

        TextTransform? head, tail;
        String separator;

        // The transform group is optional, so it may be absent when only a
        // separator is given (e.g. `custom(,_)`). Treat a missing group as an
        // empty transform, which keeps the original word casing.
        var transforms = match.group(1) ?? '';
        if (transforms.length == 1) {
          tail = TextTransformParser.parse(transforms);
        } else if (transforms.length == 2) {
          head = TextTransformParser.parse(transforms[0]);
          tail = TextTransformParser.parse(transforms[1]);
        }

        separator = match.group(2)!;

        return CaseStyle(head: head, tail: tail, separator: separator);
      } else {
        return null;
      }
    }
  }

  /// No [CaseStyle] will be applied
  static const none = 'none';

  /// Alias of [CaseStyle.none]
  static const unmodified = 'unmodified';

  /// Transforms to 'fieldName'
  static const camelCase = CaseStyle(
    head: TextTransform.lowerCase,
    tail: TextTransform.capitalCase,
  );

  /// Transforms to 'FieldName'
  static const pascalCase = CaseStyle(tail: TextTransform.capitalCase);

  /// Transforms to 'field_name'
  static const snakeCase = CaseStyle(
    tail: TextTransform.lowerCase,
    separator: '_',
  );

  /// Transforms to 'field-name'
  static const paramCase = CaseStyle(
    tail: TextTransform.lowerCase,
    separator: '-',
  );

  /// Transforms to 'fieldname'
  static const lowerCase = CaseStyle(tail: TextTransform.lowerCase);

  /// Transforms to 'FIELDNAME'
  static const upperCase = CaseStyle(tail: TextTransform.upperCase);

  /// Transforms to 'FIELD_NAME'
  static const upperSnakeCase = CaseStyle(
    tail: TextTransform.upperCase,
    separator: '_',
  );
}

extension CaseStyleTransform on CaseStyle? {
  /// Transforms a [String] to the given [CaseStyle]
  String transform(String text) {
    var style = this;
    if (style == null) {
      return text;
    } else {
      // Leading, trailing and repeated separators produce empty words.
      // Dropping them avoids empty keys and stray separators.
      var words = text.split(_splitter).where((w) => w.isNotEmpty).toList();
      if (words.isEmpty) {
        return '';
      }
      if (style.head != null) {
        words = [
          style.head.transform(words[0]),
          ...words.skip(1).map((w) => style.tail.transform(w)),
        ];
      } else if (style.tail != null) {
        words = words.map((w) => style.tail.transform(w)).toList();
      }
      return words.join(style.separator);
    }
  }
}

/// Text transformation applied to a single word.
///
/// {@category Configuration}
enum TextTransform { upperCase, lowerCase, capitalCase }

extension TextTransformParser on TextTransform {
  static TextTransform? parse(String value) {
    switch (value) {
      case 'l':
        return TextTransform.lowerCase;
      case 'u':
        return TextTransform.upperCase;
      case 'c':
        return TextTransform.capitalCase;
      default:
        return null;
    }
  }

  String asString() {
    switch (this) {
      case TextTransform.lowerCase:
        return 'lower';
      case TextTransform.upperCase:
        return 'upper';
      case TextTransform.capitalCase:
        return 'capital';
    }
  }
}

extension TextTransformer on TextTransform? {
  String transform(String text) {
    if (this == TextTransform.upperCase) {
      return text.toUpperCase();
    } else if (this == TextTransform.lowerCase) {
      return text.toLowerCase();
    } else if (this == TextTransform.capitalCase) {
      return text.isEmpty
          ? text
          : text[0].toUpperCase() + text.substring(1).toLowerCase();
    } else {
      return text;
    }
  }
}
