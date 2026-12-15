import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/services/product_photo.dart';
import 'package:image/image.dart' as image;

void main() {
  test('photo validation enforces JPEG framing and the 150 KiB limit', () {
    Uint8List framed(int length) => Uint8List(length)
      ..[0] = 0xff
      ..[1] = 0xd8
      ..[length - 2] = 0xff
      ..[length - 1] = 0xd9;
    expect(isValidProductPhoto(framed(maxProductPhotoBytes)), isTrue);
    expect(isValidProductPhoto(framed(maxProductPhotoBytes + 1)), isFalse);
    expect(isValidProductPhoto(Uint8List(512)), isFalse);
    expect(() => compressProductPhoto(Uint8List(12)), throwsFormatException);
  });

  test('compression fits detailed photos within size and dimension limits', () {
    final source = image.Image(width: 1400, height: 700, numChannels: 3);
    final random = Random(42);
    for (final pixel in source) {
      pixel.setRgb(
        random.nextInt(256),
        random.nextInt(256),
        random.nextInt(256),
      );
    }
    final jpeg = compressProductPhoto(image.encodePng(source));
    final result = image.decodeJpg(jpeg)!;
    expect(isValidProductPhoto(jpeg), isTrue);
    expect(result.width, lessThanOrEqualTo(maxProductPhotoDimension));
    expect(result.width / result.height, closeTo(2, .01));
  });

  test('compression applies EXIF rotation and removes GPS metadata', () {
    final source = image.Image(width: 120, height: 60, numChannels: 3);
    source.exif.imageIfd.orientation = 6;
    source.exif.gpsIfd[1] = image.IfdValueAscii('N');
    final original = image.encodeJpg(source);
    expect(image.decodeJpg(original)!.exif.gpsIfd[1], isNotNull);
    final result = image.decodeJpg(compressProductPhoto(original))!;
    expect((result.width, result.height), (60, 120));
    expect(result.exif.imageIfd.orientation, isNull);
    expect(result.exif.gpsIfd[1], isNull);
  });
}
