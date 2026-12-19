/// Form validation rules.
/// Each function returns an error message, or null when the value is valid.
/// This is what TextFormField.validator expects.
class Validators {
  static String? name(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Name is required';
    if (name.length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';
    final pattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
    if (!pattern.hasMatch(email)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  /// Egyptian mobile number: 11 digits that start with 010, 011, 012 or 015.
  static String? phone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(phone)) {
      return 'Enter a valid number, e.g. 01012345678';
    }
    return null;
  }

  static String? address(String? value) {
    final address = value?.trim() ?? '';
    if (address.isEmpty) return 'Address is required';
    if (address.length < 10) return 'Write the street, building and flat';
    return null;
  }
}
