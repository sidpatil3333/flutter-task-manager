/// Form validation helpers shared across Auth and Task screens.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validatePassword(String? value, {bool isSignUp = false}) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Password is required.';
    }
    if (isSignUp && password.length < 6) {
      return 'Password must be at least 6 characters long.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final confirm = value ?? '';
    if (confirm.isEmpty) {
      return 'Please confirm your password.';
    }
    if (confirm != password) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? validateTaskTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Task title is required.';
    }
    if (trimmed.length > 120) {
      return 'Task title must be 120 characters or fewer.';
    }
    return null;
  }

  static String? validateTaskDescription(String? value) {
    final text = value ?? '';
    if (text.length > 1000) {
      return 'Description must be 1000 characters or fewer.';
    }
    return null;
  }
}
