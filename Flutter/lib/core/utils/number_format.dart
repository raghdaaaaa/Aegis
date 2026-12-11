/// Formats an integer with thousands separators for display labels.
///
/// Lives in core (not in presentation) so view models can build labels
/// without widgets formatting numbers themselves.
String formatGroupedInt(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Formats a dollar amount with thousands separators and no space after `$`.
String formatMoney(double value, {int decimals = 2}) {
  final fixed = value.toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final whole = parts.first;
  final negative = whole.startsWith('-');
  final digits = negative ? whole.substring(1) : whole;
  final grouped = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(',');
    grouped.write(digits[i]);
  }
  return '\\$${negative ? '-' : ''}$grouped${parts.length > 1 ? '.${parts[1]}' : ''}';
}
