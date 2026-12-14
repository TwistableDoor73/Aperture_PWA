String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Required';
  }

  final email = value.trim();
  final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  if (!emailPattern.hasMatch(email)) {
    return 'Enter a valid email address';
  }

  return null;
}
