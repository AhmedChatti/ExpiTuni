import 'failures.dart';

/// Lightweight Result type for cross-layer error handling without exceptions.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Error<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(:final data) => success(data),
      Error<T>(:final failure) => onFailure(failure),
    };
  }
}

/// Successful result carrying [data].
final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

/// Failed result carrying a [Failure].
final class Error<T> extends Result<T> {
  const Error(this.failure);

  final Failure failure;
}
