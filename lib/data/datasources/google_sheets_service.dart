import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config.dart';
import 'dart:async';

class GoogleSheetsService {
  final String baseUrl;

  GoogleSheetsService({String? base}) : baseUrl = base ?? Config.apiBaseUrl;

  bool get _isConfigured => baseUrl.isNotEmpty && !baseUrl.contains('REPLACE_WITH_YOUR_SCRIPT_ID');

  Uri _uri(Map<String, String> params) {
    return Uri.parse(baseUrl).replace(queryParameters: params);
  }

  Future<List<dynamic>> fetchTasks({int page = 1, int pageSize = 50, String? query, String? status, DateTime? from, DateTime? to}) async {
    final params = {'action': 'list', 'page': '$page', 'pageSize': '$pageSize'};
    if (query != null && query.isNotEmpty) params['q'] = query;
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (from != null) params['from'] = from.toIso8601String();
    if (to != null) params['to'] = to.toIso8601String();
    if (!_isConfigured) return <dynamic>[]; // dev fallback when API not configured
    final uri = _uri(params);
    final res = await _retry(() => http.get(uri), retries: 3, timeoutSec: 15);
    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);
      return json['data'] as List<dynamic>;
    }
    throw HttpException('Failed to load tasks', res.statusCode);
  }

  Future<Map<String, dynamic>> createTask(Map<String, dynamic> payload) async {
    if (!_isConfigured) return {'ok': true, 'id': DateTime.now().millisecondsSinceEpoch.toString(), 'data': payload};
    final uri = Uri.parse(baseUrl);
    final body = Map<String, dynamic>.from(payload);
    body['action'] = 'CREATE';
    body['sheet'] = 'tasks';
    final res = await _retry(() => http.post(uri, body: jsonEncode(body), headers: {'Content-Type': 'application/json'}), retries: 3, timeoutSec: 15);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw HttpException('Failed to create task', res.statusCode);
  }

  Future<Map<String, dynamic>> updateTask(String id, Map<String, dynamic> payload) async {
    if (!_isConfigured) return {'ok': true, 'id': id, 'data': payload};
    final uri = Uri.parse(baseUrl);
    final body = Map<String, dynamic>.from(payload);
    body['action'] = 'UPDATE';
    body['id'] = id;
    body['sheet'] = 'tasks';
    final res = await _retry(() => http.post(uri, body: jsonEncode(body), headers: {'Content-Type': 'application/json'}), retries: 3, timeoutSec: 15);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw HttpException('Failed to update task', res.statusCode);
  }

  Future<Map<String, dynamic>> deleteTask(String id) async {
    if (!_isConfigured) return {'ok': true, 'id': id};
    final uri = Uri.parse(baseUrl);
    final body = {'action': 'DELETE', 'id': id, 'sheet': 'tasks'};
    final res = await _retry(() => http.post(uri, body: jsonEncode(body), headers: {'Content-Type': 'application/json'}), retries: 3, timeoutSec: 15);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw HttpException('Failed to delete task', res.statusCode);
  }

  // Expenses helpers (mirror task methods but target `expenses` sheet)
  Future<List<dynamic>> fetchExpenses({int page = 1, int pageSize = 50, String? query, String? category, DateTime? from, DateTime? to}) async {
    final params = {'action': 'list', 'page': '$page', 'pageSize': '$pageSize', 'sheet': 'expenses'};
    if (query != null && query.isNotEmpty) params['q'] = query;
    if (category != null && category.isNotEmpty) params['category'] = category;
    if (from != null) params['from'] = from.toIso8601String();
    if (to != null) params['to'] = to.toIso8601String();
    if (!_isConfigured) return <dynamic>[];
    final uri = _uri(params);
    final res = await _retry(() => http.get(uri), retries: 3, timeoutSec: 15);
    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);
      return json['data'] as List<dynamic>;
    }
    throw HttpException('Failed to load expenses', res.statusCode);
  }

  Future<Map<String, dynamic>> createExpense(Map<String, dynamic> payload) async {
    if (!_isConfigured) return {'ok': true, 'id': DateTime.now().millisecondsSinceEpoch.toString(), 'data': payload};
    final uri = Uri.parse(baseUrl);
    final body = Map<String, dynamic>.from(payload);
    body['action'] = 'CREATE';
    body['sheet'] = 'expenses';
    final res = await _retry(() => http.post(uri, body: jsonEncode(body), headers: {'Content-Type': 'application/json'}), retries: 3, timeoutSec: 15);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw HttpException('Failed to create expense', res.statusCode);
  }

  Future<Map<String, dynamic>> updateExpense(String id, Map<String, dynamic> payload) async {
    if (!_isConfigured) return {'ok': true, 'id': id, 'data': payload};
    final uri = Uri.parse(baseUrl);
    final body = Map<String, dynamic>.from(payload);
    body['action'] = 'UPDATE';
    body['id'] = id;
    body['sheet'] = 'expenses';
    final res = await _retry(() => http.post(uri, body: jsonEncode(body), headers: {'Content-Type': 'application/json'}), retries: 3, timeoutSec: 15);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw HttpException('Failed to update expense', res.statusCode);
  }

  Future<Map<String, dynamic>> deleteExpense(String id) async {
    if (!_isConfigured) return {'ok': true, 'id': id};
    final uri = Uri.parse(baseUrl);
    final body = {'action': 'DELETE', 'id': id, 'sheet': 'expenses'};
    final res = await _retry(() => http.post(uri, body: jsonEncode(body), headers: {'Content-Type': 'application/json'}), retries: 3, timeoutSec: 15);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw HttpException('Failed to delete expense', res.statusCode);
  }

  Future<http.Response> _retry(Future<http.Response> Function() fn, {int retries = 3, int timeoutSec = 15}) async {
    int attempt = 0;
    while (true) {
      attempt++;
      try {
        final res = await fn().timeout(Duration(seconds: timeoutSec));
        return res;
      } catch (e) {
        if (attempt >= retries) rethrow;
        final wait = Duration(milliseconds: 200 * (1 << (attempt - 1)));
        await Future.delayed(wait);
      }
    }
  }
}

class HttpException implements Exception {
  final String message;
  final int? code;
  HttpException(this.message, [this.code]);

  @override
  String toString() => 'HttpException(code: $code, message: $message)';
}
