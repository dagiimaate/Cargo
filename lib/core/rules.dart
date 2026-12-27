import 'dart:math';

const studentId = '23B1NUM0674';

// 1 кг-ын тариф
final rate = 2500 + 100 * int.parse(studentId[studentId.length - 1]);

// Утасны дугаар шалгах
bool validPhone(String value) {
  return RegExp(r'^[6-9][0-9]{7}$').hasMatch(value);
}

// Нууц үг шалгах
bool validPassword(String value) {
  return value.runes.length >= 6;
}

// Ачааны жин шалгах
bool validWeight(double kg) {
  return kg > 0 && kg <= 1000;
}

// Ачааны үнэ бодох
int price(double kg) {
  if (!validWeight(kg)) {
    throw ArgumentError('Жин буруу байна');
  }

  return max(3000, (kg * rate).round());
}

// Трак код шалгах
bool validTrackingCode(String code) {
  return RegExp(r'^[a-zA-Z0-9]{8,20}$').hasMatch(code.trim());
}

// Трак кодыг том үсэг болгох
String normalizeCode(String code) {
  if (!validTrackingCode(code)) {
    throw const FormatException('Трак код 8-20 латин үсэг, тооноос бүрдэнэ');
  }

  return code.trim().toUpperCase();
}
