import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';

/// Machine-readable `code` of an error response (`{"error": "…", "code": "RATE_LIMITED"}`).
enum ApiErrorCode {
  emailNotVerified,
  paymentsNotConfigured,
  premiumDisabled,
  emailNotConfigured,
  rateLimited,
  invalidCode,
  codeExpired,
  tooManyAttempts,
  weakPassword,
  paymentVerificationFailed,
  paymentProviderError,
  validation,
  emailInUse,
  alreadyVerified,
  emailSendFailed,
  accountSuspended,
  invalidCredentials,
  invalidPassword,
  premiumRequired,
  unauthorized,
  notFound,
  unsupportedMedia,
  mediaLimit,
  videoTooLong,
  fileTooLarge,
  mediaNotConfigured,
  mediaUploadFailed,
  unknown;

  static ApiErrorCode? parse(Object? value, {int? statusCode}) {
    final code = switch (value?.toString()) {
      'EMAIL_NOT_VERIFIED' => emailNotVerified,
      'PAYMENTS_NOT_CONFIGURED' => paymentsNotConfigured,
      'PREMIUM_DISABLED' => premiumDisabled,
      'EMAIL_NOT_CONFIGURED' => emailNotConfigured,
      'RATE_LIMITED' => rateLimited,
      'INVALID_CODE' => invalidCode,
      'CODE_EXPIRED' => codeExpired,
      'TOO_MANY_ATTEMPTS' => tooManyAttempts,
      'WEAK_PASSWORD' => weakPassword,
      'PAYMENT_VERIFICATION_FAILED' => paymentVerificationFailed,
      'PAYMENT_PROVIDER_ERROR' => paymentProviderError,
      'VALIDATION' => validation,
      'EMAIL_IN_USE' => emailInUse,
      'ALREADY_VERIFIED' => alreadyVerified,
      'EMAIL_SEND_FAILED' => emailSendFailed,
      'ACCOUNT_SUSPENDED' => accountSuspended,
      'INVALID_CREDENTIALS' => invalidCredentials,
      'INVALID_PASSWORD' => invalidPassword,
      'PREMIUM_REQUIRED' => premiumRequired,
      'UNAUTHORIZED' => unauthorized,
      'NOT_FOUND' => notFound,
      'UNSUPPORTED_MEDIA' => unsupportedMedia,
      'MEDIA_LIMIT' => mediaLimit,
      'VIDEO_TOO_LONG' => videoTooLong,
      'FILE_TOO_LARGE' => fileTooLarge,
      'MEDIA_NOT_CONFIGURED' => mediaNotConfigured,
      'MEDIA_UPLOAD_FAILED' => mediaUploadFailed,
      null || '' => null,
      _ => unknown,
    };
    // A bare 429 or 413 (e.g. from a proxy) carries no code.
    return code ??
        switch (statusCode) {
          429 => rateLimited,
          413 => fileTooLarge,
          _ => null,
        };
  }
}

class ApiException implements Exception {
  ApiException(this.message,
      {this.statusCode, this.code, this.retryAfter, this.attemptsLeft, this.isCancelled = false, this.isTimeout = false});

  /// The server's own sentence (English). Show `describeError(context.l10n, e)` instead, which
  /// translates every known case and only falls back to this text.
  final String message;

  /// HTTP status, or null when the request never reached the server.
  final int? statusCode;

  /// The server's error code (every JSON error carries one).
  final ApiErrorCode? code;

  /// Seconds to wait before retrying (`Retry-After`, `retry_after` or `resend_after`).
  final int? retryAfter;

  /// `INVALID_CODE`: wrong tries left for this code.
  final int? attemptsLeft;

  /// An upload stopped by the app itself (see [ApiClient.upload]), not a failure to report.
  final bool isCancelled;

  /// The server didn't answer in time (as opposed to being unreachable).
  final bool isTimeout;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isNetwork => statusCode == null;

  @override
  String toString() => message;
}

/// One file for [ApiClient.upload]. [openRead] is only called when the request is sent, so the
/// file is streamed from disk rather than held in memory.
class UploadFile {
  const UploadFile({required this.name, required this.length, required this.openRead});

  final String name;
  final int length;
  final Stream<List<int>> Function() openRead;
}

/// Thin JSON wrapper around `package:http` for the Flask backend.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  final http.Client _client;
  final String baseUrl;

  /// Bearer token of the logged-in user (null for guests).
  String? token;

  /// Called once when the server rejects the current token (401 on a request that sent it:
  /// expired, revoked by a password change/reset, or issued before a server upgrade). The token
  /// is dropped first, so later requests go out as a guest and can't loop on the same error.
  void Function()? onSessionExpired;

  /// The free hosting tier sleeps when idle; the first request can take ~40s.
  static const defaultTimeout = Duration(seconds: 45);

  /// 50 MB over a slow mobile connection.
  static const uploadTimeout = Duration(minutes: 5);

  Future<dynamic> get(String path, {Map<String, Object?>? query, Duration? timeout}) =>
      _send('GET', path, query: query, timeout: timeout);

  Future<dynamic> post(String path, {Object? body, Duration? timeout}) =>
      _send('POST', path, body: body, timeout: timeout);

  Future<dynamic> put(String path, {Object? body}) => _send('PUT', path, body: body);

  Future<dynamic> delete(String path, {Object? body}) => _send('DELETE', path, body: body);

  /// Sends [file] as multipart/form-data in [field]. [onProgress] reports 0–1 as bytes are handed
  /// to the connection (1 = sent, the server may still be working on it). Completing [cancel]
  /// drops the connection and fails the call with [ApiException.isCancelled].
  Future<dynamic> upload(
    String path, {
    required UploadFile file,
    String field = 'file',
    void Function(double fraction)? onProgress,
    Future<void>? cancel,
    Duration timeout = uploadTimeout,
  }) async {
    final abort = Completer<void>();
    var cancelled = false;
    cancel?.then((_) {
      cancelled = true;
      if (!abort.isCompleted) abort.complete();
    });

    Stream<List<int>> body() async* {
      var sent = 0;
      await for (final chunk in file.openRead()) {
        yield chunk;
        sent += chunk.length;
        if (file.length > 0) onProgress?.call((sent / file.length).clamp(0.0, 1.0));
      }
    }

    final request = http.AbortableMultipartRequest('POST', uri(path), abortTrigger: abort.future)
      ..files.add(http.MultipartFile(field, body(), file.length, filename: file.name));
    try {
      return await _dispatch(request, timeout);
    } on ApiException catch (e) {
      if (cancelled) throw ApiException('Upload cancelled.', isCancelled: true);
      // Timed out: also stop sending, or it would compete with the retry.
      if (e.isNetwork && !abort.isCompleted) abort.complete();
      rethrow;
    }
  }

  Uri uri(String path, [Map<String, Object?>? query]) {
    final params = <String, String>{};
    query?.forEach((key, value) {
      if (value == null) return;
      final str = value is bool ? (value ? 'true' : 'false') : value.toString();
      if (str.isNotEmpty) params[key] = str;
    });
    final base = Uri.parse('$baseUrl$path');
    return params.isEmpty ? base : base.replace(queryParameters: params);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    Duration? timeout,
  }) async {
    final request = http.Request(method, uri(path, query));
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    return _dispatch(request, timeout ?? defaultTimeout);
  }

  /// Sends any request with the session token, decodes the JSON answer and maps every failure to
  /// an [ApiException].
  Future<dynamic> _dispatch(http.BaseRequest request, Duration timeout) async {
    request.headers['Accept'] = 'application/json';
    final sentToken = token;
    if (sentToken != null) request.headers['Authorization'] = 'Bearer $sentToken';

    http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException('The server is taking too long to respond. Please try again.', isTimeout: true);
    } on http.ClientException {
      throw ApiException('Could not reach Street Zaika. Check your internet connection.');
    } catch (_) {
      throw ApiException('Could not reach Street Zaika. Check your internet connection.');
    }

    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        data = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    // Only the token that was actually sent counts (a concurrent login may have replaced it).
    if (response.statusCode == 401 && sentToken != null && sentToken == token) {
      token = null;
      onSessionExpired?.call();
    }

    String message;
    if (data is Map && (data['error'] ?? data['message']) != null) {
      message = (data['error'] ?? data['message']).toString();
    } else if (response.statusCode == 404) {
      message = 'We couldn\'t find what you were looking for.';
    } else if (response.statusCode == 413) {
      message = 'This file is too large.';
    } else if (response.statusCode >= 500) {
      message = 'Something went wrong on our side. Please try again shortly.';
    } else {
      message = 'Request failed (${response.statusCode}).';
    }
    var retryAfter = int.tryParse(response.headers['retry-after'] ?? '');
    if (data is Map) {
      for (final key in const ['retry_after', 'resend_after']) {
        final value = data[key];
        if (value is num) retryAfter = value.ceil();
      }
    }
    final attemptsLeft = data is Map && data['attempts_left'] is num ? (data['attempts_left'] as num).toInt() : null;
    throw ApiException(
      message,
      statusCode: response.statusCode,
      code: ApiErrorCode.parse(data is Map ? data['code'] : null, statusCode: response.statusCode),
      retryAfter: retryAfter,
      attemptsLeft: attemptsLeft,
    );
  }
}
