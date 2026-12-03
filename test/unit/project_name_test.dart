import 'package:flutter_test/flutter_test.dart';
import 'package:tamir_uy_mobile_flutter/utils/project_name.dart';

/// QA andoza_ai#430 «C»: a new project got the same «Mening uyim» name as the
/// one the user already had, so two cards looked alike.
void main() {
  test('a free name is used as is', () {
    expect(uniqueProjectName('Mening uyim', const []), 'Mening uyim');
    expect(uniqueProjectName('Mening uyim', const ['Oshxona']), 'Mening uyim');
  });

  test('a taken name gets the next free number', () {
    expect(
      uniqueProjectName('Mening uyim', const ['Mening uyim']),
      'Mening uyim 2',
    );
    expect(
      uniqueProjectName('Mening uyim', const ['Mening uyim', 'Mening uyim 2']),
      'Mening uyim 3',
    );
  });

  test('a gap is filled first', () {
    expect(
      uniqueProjectName('Mening uyim', const ['Mening uyim 2']),
      'Mening uyim',
    );
    expect(
      uniqueProjectName('Mening uyim', const ['Mening uyim', 'Mening uyim 3']),
      'Mening uyim 2',
    );
  });

  test('spacing and case do not make a name different', () {
    expect(
      uniqueProjectName('Mening uyim', const [' mening uyim ']),
      'Mening uyim 2',
    );
  });
}
