import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;

/// Generates a CSV string for [expenses] with columns:
/// Date, Title, Category, PaidBy, Amount.
String buildExpensesCsv(List<dynamic> expenses) {
  final buffer = StringBuffer();
  buffer.writeln('Date,Title,Category,PaidBy,Amount');

  for (final expense in expenses) {
    final date = _formatDate(_read<dynamic>(expense, 'createdAt'));
    final title = _stringify(_read<dynamic>(expense, 'title'));
    final category = _categoryForTitle(title);
    final paidBy = _stringify(_read<dynamic>(expense, 'paidBy'));
    final amount = _formatAmount(_read<dynamic>(expense, 'amount'));

    buffer.writeln(
      [
        _escapeCsv(date),
        _escapeCsv(title),
        _escapeCsv(category),
        _escapeCsv(paidBy),
        _escapeCsv(amount),
      ].join(','),
    );
  }

  return buffer.toString();
}

/// Exports [expenses] as a CSV download in the browser (Flutter Web).
///
/// Returns the generated CSV content (useful for testing/non-web contexts).
String exportExpensesToCsv(
  List<dynamic> expenses, {
  String fileName = 'split_smart_expenses.csv',
}) {
  final csv = buildExpensesCsv(expenses);
  if (!kIsWeb) return csv;

  final bytes = <int>[
    0xEF,
    0xBB,
    0xBF,
    ...csv.codeUnits,
  ]; // UTF-8 BOM for Excel
  final blob = html.Blob([bytes], 'text/csv;charset=utf-8');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..style.display = 'none';
  html.document.body?.children.add(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(url);

  return csv;
}

dynamic _read<T>(dynamic object, String field) {
  if (object is Map) return object[field];
  switch (field) {
    case 'createdAt':
      return (object as dynamic).createdAt;
    case 'title':
      return (object as dynamic).title;
    case 'paidBy':
      return (object as dynamic).paidBy;
    case 'amount':
      return (object as dynamic).amount;
    default:
      return null;
  }
}

String _stringify(dynamic value) {
  if (value == null) return '';
  return value.toString().trim();
}

String _formatDate(dynamic value) {
  if (value is DateTime) {
    final local = value.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }
  return _stringify(value);
}

String _formatAmount(dynamic value) {
  if (value is num) return value.toStringAsFixed(2);
  final parsed = double.tryParse(value?.toString() ?? '');
  if (parsed == null) return '0.00';
  return parsed.toStringAsFixed(2);
}

String _escapeCsv(String value) {
  final needsQuoting =
      value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r');
  if (!needsQuoting) return value;
  return '"${value.replaceAll('"', '""')}"';
}

String _categoryForTitle(String title) {
  final t = title.toLowerCase();
  if (t.contains('food') ||
      t.contains('dinner') ||
      t.contains('lunch') ||
      t.contains('breakfast') ||
      t.contains('cafe') ||
      t.contains('meal') ||
      t.contains('restaurant')) {
    return 'Food';
  }
  if (t.contains('cab') ||
      t.contains('uber') ||
      t.contains('fuel') ||
      t.contains('travel') ||
      t.contains('taxi') ||
      t.contains('bus') ||
      t.contains('train') ||
      t.contains('flight')) {
    return 'Travel';
  }
  if (t.contains('hotel') ||
      t.contains('room') ||
      t.contains('rent') ||
      t.contains('stay') ||
      t.contains('airbnb')) {
    return 'Stay';
  }
  return 'Other';
}
