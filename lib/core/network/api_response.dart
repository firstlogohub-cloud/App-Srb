import 'api_exception.dart';

class JsonReader {
  const JsonReader(this._json);

  factory JsonReader.of(Object? value) {
    if (value is! Map) throw const ApiException.unexpectedFormat();
    return JsonReader({for (final e in value.entries) '${e.key}': e.value});
  }

  final Map<String, dynamic> _json;

  bool has(String key) => _json[key] != null;

  T _require<T>(T? value) {
    if (value == null) throw const ApiException.unexpectedFormat();
    return value;
  }

  String? stringOrNull(String key) => switch (_json[key]) {
    null => null,
    final String value => value,
    _ => throw const ApiException.unexpectedFormat(),
  };

  String string(String key) => _require(stringOrNull(key));

  String text(String key) => stringOrNull(key) ?? '';

  int? integerOrNull(String key) => switch (_json[key]) {
    null => null,
    final int value => value,
    _ => throw const ApiException.unexpectedFormat(),
  };

  int integer(String key) => _require(integerOrNull(key));

  bool? booleanOrNull(String key) => switch (_json[key]) {
    null => null,
    final bool value => value,
    _ => throw const ApiException.unexpectedFormat(),
  };

  bool boolean(String key) => _require(booleanOrNull(key));

  double? decimalOrNull(String key) => switch (_json[key]) {
    null => null,
    final num value => value.toDouble(),
    final String value => _require(double.tryParse(value)),
    _ => throw const ApiException.unexpectedFormat(),
  };

  double decimal(String key) => _require(decimalOrNull(key));

  DateTime? dateTimeOrNull(String key) {
    final value = stringOrNull(key);
    return value == null ? null : parseLocalDateTime(value);
  }

  DateTime dateTime(String key) => _require(dateTimeOrNull(key));

  JsonReader object(String key) => JsonReader.of(_json[key]);

  JsonReader? objectOrNull(String key) =>
      _json[key] == null ? null : object(key);

  List<T> list<T>(String key, T Function(JsonReader) parse) {
    final value = _json[key];
    if (value is! List) throw const ApiException.unexpectedFormat();
    return [for (final item in value) parse(JsonReader.of(item))];
  }

  (List<T>, int) readableList<T>(String key, T Function(JsonReader) parse) {
    final value = _json[key];
    if (value is! List) throw const ApiException.unexpectedFormat();
    final items = <T>[];
    for (final item in value) {
      try {
        items.add(parse(JsonReader.of(item)));
      } on ApiException {
        continue;
      }
    }
    return (items, value.length - items.length);
  }

  List<int> integers(String key) {
    final value = _json[key];
    if (value is! List || value.any((item) => item is! int)) {
      throw const ApiException.unexpectedFormat();
    }
    return value.cast<int>();
  }
}

final _localDateTime = RegExp(
  r'^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}):(\d{2})(?::\d{2}(?:\.\d+)?)?)?$',
);

DateTime parseLocalDateTime(String value) {
  final match = _localDateTime.firstMatch(value);
  if (match == null) throw const ApiException.unexpectedFormat();
  int part(int i) => int.parse(match.group(i) ?? '0');
  return DateTime(part(1), part(2), part(3), part(4), part(5));
}

String formatApiDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

String formatApiTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

String _two(int n) => n.toString().padLeft(2, '0');

class ResultsResponse<T> {
  const ResultsResponse(this.results, {this.unreadable = 0});

  factory ResultsResponse.fromJson(Object? json, T Function(JsonReader) parse) {
    final (items, unreadable) = JsonReader.of(json)
        .readableList('results', parse);
    if (items.isEmpty && unreadable > 0) {
      throw const ApiException.unexpectedFormat();
    }
    return ResultsResponse(items, unreadable: unreadable);
  }

  final List<T> results;
  final int unreadable;

  bool get isComplete => unreadable == 0;
}
