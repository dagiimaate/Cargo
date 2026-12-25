// TODO Implement this library.
bool validPhone(String value) {
  return RegExp(r'^[6-9][0-9]{7}$').hasMatch(value);
}

bool validPassword(String value) {
  return value.length >= 6;
}
