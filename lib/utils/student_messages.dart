/// Turns server / network failures into messages a student can understand.
/// Technical details (status codes, exceptions) must never reach the screen.
class StudentMessages {
  static const String noConnection =
      'We could not connect. Please check your internet connection and try again.';
  static const String tryAgain =
      'Something went wrong on our side. Please try again after some time.';
  static const String sessionExpired =
      'Your login has expired. Please log out, log in again and then save your changes.';
  static const String aadhaarTaken =
      'This Aadhaar number is already registered. Please contact your coach or admin.';
  static const String nsrsTaken =
      'This NSRS ID is already registered. Please check the ID, or contact your coach or admin.';
  static const String alreadyRegistered =
      'A student with this name and mobile number is already registered. '
      'Please log in, or contact your coach or admin.';

  /// [serverMessage] is only used to recognise the problem, never shown as it is.
  static String fromServer(int statusCode, dynamic serverMessage) {
    final text = (serverMessage ?? '').toString().toLowerCase();

    if (text.contains('nsrs id is required')) {
      return 'Please enter your NSRS ID.';
    }
    if (text.contains('nsrs id must be')) {
      return 'NSRS ID must be exactly 10 letters and numbers. Please check it.';
    }
    if (text.contains('already exist')) {
      if (text.contains('aadhaar')) return aadhaarTaken;
      if (text.contains('nsrs')) return nsrsTaken;
      return alreadyRegistered;
    }
    if (statusCode == 401 || statusCode == 403) return sessionExpired;
    if (statusCode == 404) {
      return 'We could not find your record. Please contact your coach or admin.';
    }
    if (statusCode == 413) {
      return 'Your photo or document is too large. Please upload a smaller file.';
    }
    return tryAgain;
  }
}
