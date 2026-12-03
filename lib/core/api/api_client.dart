import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../env.dart';
import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {required this.host, this._store});

  factory ApiClient.connect({required String host, SecureStore? store}) =>
      ApiClient(http.Client(), host: host, store: store);

  static const timeout = Duration(seconds: 10);

  final http.Client _client;
  final String host;
  final SecureStore? _store;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', Uri.https(host, path, query));

  Future<Object?> post(String path, Map<String, dynamic> body) =>
      _send('POST', Uri.https(host, path), body: body, expected: 201);

  Future<Object?> put(String path, Map<String, dynamic> body) =>
      _send('PUT', Uri.https(host, path), body: body);

  Future<Object?> delete(String path) => _send('DELETE', Uri.https(host, path));

  Future<Object?> _send(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
    int? expected,
  }) async {
    final headers = await _headers(body != null);
    final watch = Stopwatch()..start();
    final http.Response response;
    try {
      response = await _request(method, uri, headers, body).timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }
    if (kDebugMode) {
      log(
        '$method ${uri.path} ${response.statusCode} ${watch.elapsedMilliseconds}ms',
        name: 'api',
      );
    }
    _check(response, expected);
    return _decode(response);
  }

  Future<Map<String, String>> _headers(bool hasBody) async {
    final token = host == Env.countriesHost
        ? Env.countriesKey
        : await _store?.readToken();
    return {
      'Accept': 'application/json',
      if (hasBody) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _request(
    String method,
    Uri uri,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) {
    final encoded = body == null ? null : jsonEncode(body);
    return switch (method) {
      'POST' => _client.post(uri, headers: headers, body: encoded),
      'PUT' => _client.put(uri, headers: headers, body: encoded),
      'DELETE' => _client.delete(uri, headers: headers),
      _ => _client.get(uri, headers: headers),
    };
  }

  void _check(http.Response response, int? expected) {
    final status = response.statusCode;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status >= 400) throw BadRequestException(status);
    if (expected != null && status != expected) {
      throw BadResponseException('expected $expected, got $status');
    }
  }

  Object? _decode(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const BadResponseException('body is not valid JSON');
    }
  }
}
