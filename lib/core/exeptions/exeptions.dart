import 'package:geolocator_platform_interface/src/enums/location_permission.dart';

abstract class AppException implements Exception {
  final String message;
  final int? statusCode;
  final StackTrace? stackTrace;

  const AppException({
    required this.message,
    this.statusCode,
    this.stackTrace,
  });

  @override
  String toString() => '$runtimeType: $message'
      '${statusCode != null ? ' (Status $statusCode)' : ''}'
      '${stackTrace != null ? '\n$stackTrace' : ''}';
}

class ServerException extends AppException {
  const ServerException({
    required super.message,
    super.statusCode,
    super.stackTrace,
  });

  factory ServerException.fromResponse(dynamic response) {
    try {
      final code = response.statusCode as int;
      final body = response.data as Map<String, dynamic>;
      return ServerException(
        message: body['message'] as String? ?? 'Server error occurred',
        statusCode: code,
      );
    } catch (_) {
      return const ServerException(message: 'Unknown server error');
    }
  }
}

class CacheException extends AppException {
  const CacheException({
    required super.message,
    super.stackTrace,
  });

  factory CacheException.fromError(Error error) {
    return CacheException(
      message: error.toString(),
      stackTrace: error.stackTrace,
    );
  }
}

class LocationException extends AppException {
  const LocationException({
    required super.message,
    super.stackTrace,
  });
}

class LocationServiceDisabledException extends LocationException {
  const LocationServiceDisabledException()
      : super(message: 'Location services are disabled');
}

class LocationPermissionDeniedException extends LocationException {
  final bool isPermanent;

  const LocationPermissionDeniedException(LocationPermission permission, {this.isPermanent = false})
      : super(
    message: isPermanent
        ? 'Location permissions permanently denied'
        : 'Location permissions denied',
  );
}

class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.stackTrace,
  });
}

class NoInternetException extends NetworkException {
  const NoInternetException()
      : super(message: 'No internet connection available');
}

class TimeoutException extends NetworkException {
  const TimeoutException()
      : super(message: 'Request timed out');
}

class ParsingException extends AppException {
  const ParsingException({
    required super.message,
    super.stackTrace,
  });

  factory ParsingException.fromError(Error error) {
    return ParsingException(
      message: error.toString(),
      stackTrace: error.stackTrace,
    );
  }
}

class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.statusCode,
  });
}

class UnauthorizedException extends AuthException {
  const UnauthorizedException()
      : super(message: 'Authentication required', statusCode: 401);
}

class TokenExpiredException extends AuthException {
  const TokenExpiredException()
      : super(message: 'Session expired', statusCode: 403);
}

class DatabaseException extends AppException {
  const DatabaseException({
    required super.message,
    super.stackTrace,
  });

  factory DatabaseException.fromError(Error error) {
    return DatabaseException(
      message: error.toString(),
      stackTrace: error.stackTrace,
    );
  }
}

class ValidationException extends AppException {
  final Map<String, List<String>> errors;

  const ValidationException({
    required this.errors,
  }) : super(message: 'Validation failed');

  String get formattedErrors {
    return errors.entries
        .map((e) => '${e.key}: ${e.value.join(", ")}')
        .join('\n');
  }

  @override
  String toString() => '$runtimeType: $message\n$formattedErrors';
}