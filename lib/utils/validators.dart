import '../variant.dart';

String? validatePatientName(String? v){
  if (v==null || v.trim().isEmpty){
    return 'Please enter the name of the patient';
  }
  return null;
}

String? validatePhone(String? v) {
  final value = v?.trim() ?? '';
  if (value.isEmpty) {
    return 'Enter a phone number';
  }
  final isDigitsOnly = RegExp(r'^\d+$').hasMatch(value);
  if (!isDigitsOnly || value.length != 11 || !value.startsWith(phonePrefix)) {
    return 'Phone must be 11 digits and start with $phonePrefix';
  }
  return null;
}

String? validateDate(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Choose a date';
  }
  return null;
}

String? validateTime(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Choose a time';
  }
  return null;
}
