/// Base failure type used across domain and data layers.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
