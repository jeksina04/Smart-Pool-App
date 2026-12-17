abstract class Failure {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});
}

/// Returned when server responds with 500+ or unexpected response format
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.statusCode});
}

/// Returned when internet is disconnected or connection times out
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Please check your connection and try again.',
  ]);
}

/// Returned when API responds with 401 Unauthorized / Token Expired
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Session expired. Please sign in again.',
  ]);
}

/// Returned when API responds with 422 Validation Error
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.statusCode});
}

/// Returned when API responds with 429 Too Many Requests
class RateLimitFailure extends Failure {
  final int retryAfterSeconds;

  const RateLimitFailure(
      super.message, {
        required this.retryAfterSeconds,
      });
}

/// Returned when add-on fee changes (HTTP 409 Conflict)
class FeeChangedFailure extends Failure {
  final dynamic updatedQuote;

  const FeeChangedFailure(
      super.message, {
        this.updatedQuote,
      });
}

/// Catch-all for unexpected local or parsing errors
class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'An unexpected error occurred. Please try again.',
  ]);
}

// Returned when payment methods cannot be added or accessed
class PaymentMethodsUnavailableFailure extends Failure {
  const PaymentMethodsUnavailableFailure([
    super.message = 'Payment methods are currently unavailable.',
  ]);
}

// Returned when payment operation conflicts with current payment state
class PaymentConflictFailure extends Failure {
  const PaymentConflictFailure(
      super.message, {
        super.statusCode,
      });
}