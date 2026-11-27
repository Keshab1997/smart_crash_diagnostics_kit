/// A lightweight breadcrumb captured prior to an error or user feedback report.
class DiagnosticBreadcrumb {
  const DiagnosticBreadcrumb({
    required this.timestampUtc,
    required this.category,
    required this.message,
  });

  factory DiagnosticBreadcrumb.fromJson(Map<String, dynamic> json) {
    return DiagnosticBreadcrumb(
      timestampUtc:
          DateTime.tryParse(json['ts'] as String? ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      category: json['cat'] as String? ?? 'app',
      message: json['msg'] as String? ?? '',
    );
  }

  final DateTime timestampUtc;
  final String category;
  final String message;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'ts': timestampUtc.toIso8601String(),
    'cat': category,
    'msg': message,
  };
}

/// A sanitized error or crash event persisted in the offline ring-buffer.
class DiagnosticErrorEntry {
  const DiagnosticErrorEntry({
    required this.timestampUtc,
    required this.source,
    required this.errorSummary,
    required this.stackTrace,
    required this.fatal,
  });

  factory DiagnosticErrorEntry.fromJson(Map<String, dynamic> json) {
    return DiagnosticErrorEntry(
      timestampUtc:
          DateTime.tryParse(json['ts'] as String? ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      source: json['src'] as String? ?? 'runtime',
      errorSummary: json['err'] as String? ?? 'Unknown error',
      stackTrace: json['stack'] as String? ?? '',
      fatal: json['fatal'] as bool? ?? false,
    );
  }

  final DateTime timestampUtc;
  final String source;
  final String errorSummary;
  final String stackTrace;
  final bool fatal;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'ts': timestampUtc.toIso8601String(),
    'src': source,
    'err': errorSummary,
    'stack': stackTrace,
    'fatal': fatal,
  };
}
