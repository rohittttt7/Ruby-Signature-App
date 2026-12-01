import 'package:material_ui/material_ui.dart';

String? requiredField(String? value) =>
    (value ?? '').trim().isEmpty ? 'This field is required.' : null;

String? mobileField(String? value) {
  final mobile = (value ?? '').trim();
  final digits = mobile.replaceAll(RegExp(r'[^0-9]'), '');
  return RegExp(r'^\+?[0-9 ()-]+$').hasMatch(mobile) &&
          digits.length >= 10 &&
          digits.length <= 15
      ? null
      : 'Enter a valid mobile number.';
}

String? emailField(String? value) {
  final email = (value ?? '').trim();
  return email.isEmpty || RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
      ? null
      : 'Enter a valid email address.';
}

bool isPastDate(DateTime date, DateTime today) =>
    DateUtils.dateOnly(date).isBefore(DateUtils.dateOnly(today));

String? appointmentDateError(DateTime? date, DateTime today) {
  if (date == null) return 'Choose a preferred date.';
  return isPastDate(date, today) ? 'Choose today or a future date.' : null;
}

String requestSummary(String subject, Map<String, String> details) => [
  subject,
  '',
  for (final field in details.entries)
    if (field.value.trim().isNotEmpty) '${field.key}: ${field.value.trim()}',
].join('\n');
