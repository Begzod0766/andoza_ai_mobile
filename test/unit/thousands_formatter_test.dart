import 'package:tamir_uy_mobile_flutter/utils/currency.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

TextEditingValue _type(String old, String now, {int? cursor}) => ThousandsInputFormatter().formatEditUpdate(
      TextEditingValue(text: old, selection: TextSelection.collapsed(offset: old.length)),
      TextEditingValue(text: now, selection: TextSelection.collapsed(offset: cursor ?? now.length)),
    );

void main() {
  group('ThousandsInputFormatter', () {
    test('groups by three as you type', () {
      expect(_type('', '1').text, '1');
      expect(_type('120', '1200').text, '1 200');
      expect(_type('120 000', '120 0000').text, '1 200 000');
      expect(_type('', '1250000').text, '1 250 000');
    });

    test('cursor sits after the typed digit at the end', () {
      final v = _type('1 200', '1 2000');
      expect(v.text, '12 000');
      expect(v.selection.baseOffset, v.text.length);
    });

    test('cursor keeps its place among digits when editing in the middle', () {
      // Typing "5" after the first "1" of "1 200 000".
      final v = _type('1 200 000', '15 200 000', cursor: 2);
      expect(v.text, '15 200 000');
      expect(v.selection.baseOffset, 2);
    });

    test('deleting a group space removes nothing visible and keeps the number', () {
      final v = _type('1 200', '1200', cursor: 1);
      expect(v.text, '1 200');
    });

    test('drops non-digits, leading zeros, and empties to nothing', () {
      expect(_type('', '12a3').text, '123');
      expect(_type('', '007').text, '7');
      expect(_type('', '0').text, '0');
      expect(_type('1', '').text, '');
    });

    test('more than 12 digits is cut to 12', () {
      const twelve = '999 999 999 999';
      expect(_type(twelve, '${twelve}9').text, twelve);
      expect(_type('', '1' * 20).text, '111 111 111 111');
    });
  });

  group('parseAmount', () {
    test('reads grouped and plain text', () {
      expect(parseAmount('1 250 000'), 1250000);
      expect(parseAmount('120000'), 120000);
      expect(parseAmount(' 12 000 '), 12000);
    });
    test('empty is null', () {
      expect(parseAmount(''), isNull);
      expect(parseAmount('  '), isNull);
    });
  });
}
