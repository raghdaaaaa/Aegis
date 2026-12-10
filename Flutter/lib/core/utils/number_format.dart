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
