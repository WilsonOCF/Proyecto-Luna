import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lueur/features/luna/presentation/screens/dose_feed_screen.dart';

void main() {
  test('la dosis de risa trae 10 videos guardados en la app', () {
    expect(kDoseVideos, hasLength(10));
    for (final v in kDoseVideos) {
      expect(File(v.asset).existsSync(), isTrue, reason: v.asset);
      expect(v.category, isNotEmpty);
    }
  });
}
