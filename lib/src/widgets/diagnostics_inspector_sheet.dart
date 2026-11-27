import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../crash_diagnostics_controller.dart';
import '../models/diagnostics_strings.dart';

/// Material 3 modal bottom sheet inspecting recent breadcrumbs & captured
/// errors, with one-tap Copy Report and Clear Logs.
class DiagnosticsInspectorSheet extends StatelessWidget {
  const DiagnosticsInspectorSheet({
    super.key,
    required this.controller,
    this.strings = const DiagnosticsStrings.en(),
  });

  final CrashDiagnosticsController controller;
  final DiagnosticsStrings strings;

  static Future<void> show(
    BuildContext context, {
    required CrashDiagnosticsController controller,
    DiagnosticsStrings strings = const DiagnosticsStrings.en(),
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext _) =>
          DiagnosticsInspectorSheet(controller: controller, strings: strings),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (BuildContext context, ScrollController scrollController) {
        return ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, Widget? _) {
            final errors = controller.errors;
            final crumbs = controller.breadcrumbs;

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(Icons.bug_report_rounded, color: colors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          strings.sheetTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (errors.isNotEmpty || crumbs.isNotEmpty)
                        TextButton.icon(
                          onPressed: () async {
                            await controller.clearAll();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(strings.clearedSnackBar),
                                ),
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.delete_sweep_rounded,
                            size: 18,
                          ),
                          label: Text(strings.clearLogsLabel),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      final report = controller.exportReportText();
                      await Clipboard.setData(ClipboardData(text: report));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(strings.copiedSnackBar)),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_all_rounded, size: 18),
                    label: Text(strings.copyReportLabel),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: errors.isEmpty && crumbs.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.verified_user_rounded,
                                    size: 48,
                                    color: colors.primary,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    strings.emptyTitle,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    strings.emptySubtitle,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView(
                            controller: scrollController,
                            children: <Widget>[
                              if (errors.isNotEmpty) ...<Widget>[
                                Text(
                                  '${strings.errorsHeading} (${errors.length})',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...errors.map(
                                  (e) => Card(
                                    elevation: 0,
                                    color: colors.surfaceContainerLow,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ExpansionTile(
                                      title: Text(
                                        e.errorSummary,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${e.source} • ${e.timestampUtc.toIso8601String()}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      trailing: e.fatal
                                          ? Chip(
                                              label: Text(strings.fatalBadge),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            )
                                          : null,
                                      children: <Widget>[
                                        if (e.stackTrace.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                              16,
                                              0,
                                              16,
                                              12,
                                            ),
                                            child: SelectableText(
                                              e.stackTrace,
                                              style: const TextStyle(
                                                fontFamily: 'monospace',
                                                fontSize: 11.5,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (crumbs.isNotEmpty) ...<Widget>[
                                Text(
                                  '${strings.breadcrumbsHeading} (${crumbs.length})',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...crumbs.reversed
                                    .take(15)
                                    .map(
                                      (b) => ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        leading: const Icon(
                                          Icons.adjust_rounded,
                                          size: 16,
                                        ),
                                        title: Text(
                                          '[${b.category}] ${b.message}',
                                        ),
                                        subtitle: Text(
                                          b.timestampUtc.toIso8601String(),
                                        ),
                                      ),
                                    ),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
