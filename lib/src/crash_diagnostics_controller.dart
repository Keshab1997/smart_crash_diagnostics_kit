import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/diagnostic_entry.dart';
import 'secret_redactor.dart';

/// Offline-first ring-buffer controller for capturing uncaught Flutter/async
/// errors and breadcrumbs without Firebase Crashlytics.
class CrashDiagnosticsController extends ChangeNotifier {
  CrashDiagnosticsController({
    required SharedPreferences prefs,
    required this.appName,
    this.appVersion = '1.0.0',
    this.maxErrors = 50,
    this.maxBreadcrumbs = 60,
    this.maxStackLines = 16,
  }) : _prefs = prefs {
    _loadFromPrefs();
  }

  static const String _errorsKey = 'smart_diag_errors_v1';
  static const String _breadcrumbsKey = 'smart_diag_breadcrumbs_v1';

  final SharedPreferences _prefs;
  final String appName;
  final String appVersion;
  final int maxErrors;
  final int maxBreadcrumbs;
  final int maxStackLines;

  final List<DiagnosticErrorEntry> _errors = <DiagnosticErrorEntry>[];
  final List<DiagnosticBreadcrumb> _breadcrumbs = <DiagnosticBreadcrumb>[];
  bool _hooksInstalled = false;

  /// Convenience async initializer.
  static Future<CrashDiagnosticsController> init({
    required String appName,
    String appVersion = '1.0.0',
    int maxErrors = 50,
    int maxBreadcrumbs = 60,
    bool installErrorHooks = true,
    SharedPreferences? prefs,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    final controller = CrashDiagnosticsController(
      prefs: resolvedPrefs,
      appName: appName,
      appVersion: appVersion,
      maxErrors: maxErrors,
      maxBreadcrumbs: maxBreadcrumbs,
    );
    if (installErrorHooks) {
      controller.installGlobalErrorHooks();
    }
    return controller;
  }

  List<DiagnosticErrorEntry> get errors =>
      List<DiagnosticErrorEntry>.unmodifiable(_errors);

  List<DiagnosticBreadcrumb> get breadcrumbs =>
      List<DiagnosticBreadcrumb>.unmodifiable(_breadcrumbs);

  int get errorCount => _errors.length;

  /// Installs non-destructive hooks onto [FlutterError.onError] and
  /// [PlatformDispatcher.instance.onError], chaining existing handlers.
  void installGlobalErrorHooks() {
    if (_hooksInstalled) return;
    _hooksInstalled = true;

    final previousFlutterHandler = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      unawaited(
        recordError(
          details.exception,
          details.stack,
          source: details.library ?? 'flutter_framework',
          fatal: false,
        ),
      );
      if (previousFlutterHandler != null) {
        previousFlutterHandler(details);
      } else {
        FlutterError.presentError(details);
      }
    };

    final previousPlatformHandler = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      unawaited(
        recordError(error, stack, source: 'platform_dispatcher', fatal: true),
      );
      if (previousPlatformHandler != null) {
        return previousPlatformHandler(error, stack);
      }
      return true;
    };
  }

  /// Appends a sanitized breadcrumb to help trace steps leading to a bug.
  Future<void> addBreadcrumb(
    String message, {
    String category = 'navigation',
    DateTime? timestamp,
  }) async {
    final entry = DiagnosticBreadcrumb(
      timestampUtc: (timestamp ?? DateTime.now()).toUtc(),
      category: SecretRedactor.scrub(category.trim()),
      message: SecretRedactor.scrub(message.trim()),
    );
    _breadcrumbs.add(entry);
    while (_breadcrumbs.length > maxBreadcrumbs) {
      _breadcrumbs.removeAt(0);
    }
    await _persistBreadcrumbs();
    notifyListeners();
  }

  /// Records a sanitized error & truncated stack trace in the ring-buffer.
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    String source = 'manual',
    bool fatal = false,
    DateTime? timestamp,
  }) async {
    final rawSummary = SecretRedactor.scrub(error.toString());
    final rawStack = stackTrace == null
        ? ''
        : SecretRedactor.scrub(
            stackTrace.toString().split('\n').take(maxStackLines).join('\n'),
          );

    final entry = DiagnosticErrorEntry(
      timestampUtc: (timestamp ?? DateTime.now()).toUtc(),
      source: SecretRedactor.scrub(source),
      errorSummary: rawSummary.length > 500
          ? '${rawSummary.substring(0, 500)}…'
          : rawSummary,
      stackTrace: rawStack,
      fatal: fatal,
    );
    _errors.insert(0, entry);
    if (_errors.length > maxErrors) {
      _errors.removeRange(maxErrors, _errors.length);
    }
    await _persistErrors();
    notifyListeners();
  }

  /// Clears all persisted errors and breadcrumbs.
  Future<void> clearAll() async {
    _errors.clear();
    _breadcrumbs.clear();
    await _prefs.remove(_errorsKey);
    await _prefs.remove(_breadcrumbsKey);
    notifyListeners();
  }

  /// Compact metadata map ready to attach to `smart_review_feedback` reports.
  Map<String, dynamic> toSummaryMap() {
    return <String, dynamic>{
      'error_count': _errors.length,
      'latest_error': _errors.isEmpty ? null : _errors.first.errorSummary,
      'latest_error_at': _errors.isEmpty
          ? null
          : _errors.first.timestampUtc.toIso8601String(),
      'recent_breadcrumbs': _breadcrumbs.reversed
          .take(5)
          .map((DiagnosticBreadcrumb b) => '[${b.category}] ${b.message}')
          .toList(),
    };
  }

  /// Formats a human-readable, redacted plain-text report for support emails,
  /// GitHub issues, or clipboard sharing.
  String exportReportText({Map<String, String>? extraContext}) {
    final buf = StringBuffer()
      ..writeln('=== Smart Crash Diagnostics Report ===')
      ..writeln('App: $appName ($appVersion)')
      ..writeln('Platform: ${defaultTargetPlatform.name} (web=$kIsWeb)')
      ..writeln('Generated (UTC): ${DateTime.now().toUtc().toIso8601String()}');

    if (extraContext != null && extraContext.isNotEmpty) {
      extraContext.forEach((String k, String v) {
        buf.writeln('$k: ${SecretRedactor.scrub(v)}');
      });
    }

    buf
      ..writeln('')
      ..writeln('--- Recent Breadcrumbs (${_breadcrumbs.length}) ---');
    if (_breadcrumbs.isEmpty) {
      buf.writeln('(none)');
    } else {
      for (final b in _breadcrumbs.reversed.take(20)) {
        buf.writeln(
          '${b.timestampUtc.toIso8601String()} [${b.category}] ${b.message}',
        );
      }
    }

    buf
      ..writeln('')
      ..writeln('--- Captured Errors (${_errors.length}) ---');
    if (_errors.isEmpty) {
      buf.writeln('(none)');
    } else {
      for (final e in _errors.take(20)) {
        final tag = e.fatal ? 'FATAL' : 'ERROR';
        buf.writeln(
          '[${e.timestampUtc.toIso8601String()}] $tag (${e.source}): ${e.errorSummary}',
        );
        if (e.stackTrace.isNotEmpty) {
          buf.writeln(e.stackTrace);
        }
        buf.writeln('---');
      }
    }
    return buf.toString();
  }

  void _loadFromPrefs() {
    final rawErrors = _prefs.getString(_errorsKey);
    if (rawErrors != null && rawErrors.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawErrors) as List<dynamic>;
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            _errors.add(DiagnosticErrorEntry.fromJson(item));
          }
        }
      } catch (_) {
        // Ignore corrupted cache entries safely.
      }
    }

    final rawCrumbs = _prefs.getString(_breadcrumbsKey);
    if (rawCrumbs != null && rawCrumbs.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawCrumbs) as List<dynamic>;
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            _breadcrumbs.add(DiagnosticBreadcrumb.fromJson(item));
          }
        }
      } catch (_) {
        // Ignore corrupted cache entries safely.
      }
    }
  }

  Future<void> _persistErrors() async {
    final payload = jsonEncode(
      _errors.map((DiagnosticErrorEntry e) => e.toJson()).toList(),
    );
    await _prefs.setString(_errorsKey, payload);
  }

  Future<void> _persistBreadcrumbs() async {
    final payload = jsonEncode(
      _breadcrumbs.map((DiagnosticBreadcrumb b) => b.toJson()).toList(),
    );
    await _prefs.setString(_breadcrumbsKey, payload);
  }
}
