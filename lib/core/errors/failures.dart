import '../exeptions/exeptions.dart';

abstract class Failure {
  final String message;
  final int? statusCode;
  final StackTrace? stackTrace;

  const Failure({
    required this.message,
    this.statusCode,
    this.stackTrace,
  });
}

class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    super.statusCode,
    super.stackTrace,
  });

  factory ServerFailure.fromException(ServerException e) {
    return ServerFailure(
      message: e.message,
      statusCode: e.statusCode,
      stackTrace: e.stackTrace,
    );
  }
}
class UnknownFailure extends Failure{
  UnknownFailure({required super.message});

}
class NetworkFailure extends Failure {
  const NetworkFailure([StackTrace? stackTrace])
      : super(message: 'No internet connection', stackTrace: stackTrace);

  @override
  String toString() => 'NetworkFailure: $message';
}