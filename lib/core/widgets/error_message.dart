import '../api/api_exception.dart';

String describeError(ApiException error) => switch (error) {
  NoConnectionException() => 'No connection. Check your network.',
  UnauthorizedException() => 'Sign-in failed (401). Check your credentials.',
  NotFoundException() => 'Not found (404).',
  BadRequestException(:final statusCode) => 'Request rejected ($statusCode).',
  ServerException(:final statusCode) => 'Server error ($statusCode).',
  BadResponseException() => 'Unexpected response from the server.',
};
