import 'dart:async';

import 'package:flutter/material.dart';

import '../crash_diagnostics_controller.dart';
import '../models/diagnostics_strings.dart';
import 'diagnostics_inspector_sheet.dart';

/// Drop-in Settings tile showing captured error count and opening
/// [DiagnosticsInspectorSheet].
class DiagnosticsSettingsTile extends StatelessWidget {
  const DiagnosticsSettingsTile({
    super.key,
    required this.controller,
    this.strings = const DiagnosticsStrings.en(),
  });

  final CrashDiagnosticsController controller;
  final DiagnosticsStrings strings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final count = controller.errorCount;
        return ListTile(
          leading: Icon(
            count > 0 ? Icons.bug_report_rounded : Icons.verified_user_outlined,
            color: count > 0 ? colors.error : null,
          ),
          title: Text(strings.tileTitle),
          subtitle: Text(strings.formatCountSubtitle(count)),
          trailing: count > 0
              ? Badge(
                  label: Text('$count'),
                  child: const Icon(Icons.chevron_right_rounded),
                )
              : const Icon(Icons.chevron_right_rounded),
          onTap: () {
            unawaited(
              DiagnosticsInspectorSheet.show(
                context,
                controller: controller,
                strings: strings,
              ),
            );
          },
        );
      },
    );
  }
}
