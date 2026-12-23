import 'dart:async';

extension ParallelWait<T> on Future<T> {
  Future<T> unwrapped() async {
    try {
      return await this;
    } on ParallelWaitError<dynamic, dynamic> catch (e) {
      for (final error in _errors(e.errors)) {
        if (error != null) {
          Error.throwWithStackTrace(error.error, error.stackTrace);
        }
      }
      rethrow;
    }
  }

  List<AsyncError?> _errors(Object? errors) => switch (errors) {
    (AsyncError? a, AsyncError? b) => [a, b],
    (AsyncError? a, AsyncError? b, AsyncError? c) => [a, b, c],
    (AsyncError? a, AsyncError? b, AsyncError? c, AsyncError? d) => [
      a,
      b,
      c,
      d,
    ],
    _ => const [],
  };
}
