import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    this.host = 'jsonplaceholder.typicode.com',
    SecureStore? secureStore,
  }) : _secureStore = secureStore ?? const SecureStore();

  final http.Client _client;
  final String host;
  final SecureStore _secureStore;

  Future<Map<String, String>> get headers async {
    final token = await _secureStore.readToken();

    return {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      final response = await call().timeout(const Duration(seconds: 10));

      if (kDebugMode) {
        log('${response.statusCode} ${response.request?.url}', name: 'api');
      }

      return response;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response response) {
    if (response.statusCode == 401) {
      throw const UnauthorizedException();
    }

    if (response.statusCode == 404) {
      throw const NotFoundException();
    }

    if (response.statusCode >= 500) {
      throw ServerException(response.statusCode);
    }
  }

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  Future<dynamic> get(Uri uri) async {
    final requestHeaders = await headers;

    final response = await _send(
      () => _client.get(uri, headers: requestHeaders),
    );

    _check(response);
    return _decode(response);
  }

  Future<dynamic> post(Uri uri, Map<String, dynamic> body) async {
    final requestHeaders = await headers;

    final response = await _send(
      () => _client.post(
        uri,
        headers: {...requestHeaders, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );

    _check(response);
    return _decode(response);
  }
}
