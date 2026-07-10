class Validators {
  Validators._();

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required';
    }
    return null;
  }

  static String? fullName(String? value) {
    final requiredError = required(value, field: 'Full name');
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 3) {
      return 'Full name must be at least 3 characters';
    }
    return null;
  }

  static String? phoneNumber(String? value) {
    final requiredError = required(value, field: 'Phone number');
    if (requiredError != null) return requiredError;

    final phoneRegex = RegExp(r'^(0|\+84)[0-9]{9,10}$');
    if (!phoneRegex.hasMatch(value!.trim())) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? password(String? value) {
    final requiredError = required(value, field: 'Password');
    if (requiredError != null) return requiredError;
    if (value!.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final requiredError = required(value, field: 'Confirm password');
    if (requiredError != null) return requiredError;
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}
