/// Built-in English & বাংলা UI strings for `smart_crash_diagnostics_kit`.
class DiagnosticsStrings {
  const DiagnosticsStrings({
    required this.tileTitle,
    required this.tileSubtitleClean,
    required this.tileSubtitleCountPrefix,
    required this.tileSubtitleCountSuffix,
    required this.sheetTitle,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.copyReportLabel,
    required this.copiedSnackBar,
    required this.clearLogsLabel,
    required this.clearedSnackBar,
    required this.breadcrumbsHeading,
    required this.errorsHeading,
    required this.fatalBadge,
  });

  const DiagnosticsStrings.en()
    : tileTitle = 'Crash & Debug Logs',
      tileSubtitleClean = 'No recent errors recorded',
      tileSubtitleCountPrefix = '',
      tileSubtitleCountSuffix = ' recent issue(s) recorded locally',
      sheetTitle = 'App Diagnostics',
      emptyTitle = 'Everything looks healthy!',
      emptySubtitle = 'Errors are stored offline on your device with sensitive tokens scrubbed.',
      copyReportLabel = 'Copy Debug Log',
      copiedSnackBar = 'Diagnostic report copied to clipboard',
      clearLogsLabel = 'Clear',
      clearedSnackBar = 'Diagnostic logs cleared',
      breadcrumbsHeading = 'Recent Breadcrumbs',
      errorsHeading = 'Captured Errors',
      fatalBadge = 'FATAL';

  const DiagnosticsStrings.bn()
    : tileTitle = 'ক্র্যাশ ও ডিবাগ লগ',
      tileSubtitleClean = 'সাম্প্রতিক কোনো সমস্যা পাওয়া যায়নি',
      tileSubtitleCountPrefix = 'ডিভাইসে ',
      tileSubtitleCountSuffix = 'টি সাম্প্রতিক এরর সেভ আছে',
      sheetTitle = 'অ্যাপ ডায়াগনস্টিকস',
      emptyTitle = 'সবকিছু ঠিকঠাক চলছে!',
      emptySubtitle =
          'গোপন টোকেন মুছে শুধু এরর লগ অফলাইনে আপনার ফোনে সেভ থাকে।',
      copyReportLabel = 'ডিবাগ লগ কপি করুন',
      copiedSnackBar = 'ডায়াগনস্টিক রিপোর্ট কপি হয়েছে',
      clearLogsLabel = 'মুছুন',
      clearedSnackBar = 'সব এরর লগ মুছে ফেলা হয়েছে',
      breadcrumbsHeading = 'সাম্প্রতিক অ্যাক্টিভিটি',
      errorsHeading = 'ধরা পড়া এররসমূহ',
      fatalBadge = 'ক্র্যাশ';

  final String tileTitle;
  final String tileSubtitleClean;
  final String tileSubtitleCountPrefix;
  final String tileSubtitleCountSuffix;
  final String sheetTitle;
  final String emptyTitle;
  final String emptySubtitle;
  final String copyReportLabel;
  final String copiedSnackBar;
  final String clearLogsLabel;
  final String clearedSnackBar;
  final String breadcrumbsHeading;
  final String errorsHeading;
  final String fatalBadge;

  String formatCountSubtitle(int count) {
    if (count <= 0) return tileSubtitleClean;
    return '$tileSubtitleCountPrefix$count$tileSubtitleCountSuffix';
  }
}
