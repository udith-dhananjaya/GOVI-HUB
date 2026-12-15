import 'dart:typed_data';

import 'package:image/image.dart' as image;

const maxProductPhotoBytes = 150 * 1024;
const maxProductPhotoDimension = 1024;

bool isValidProductPhoto(Uint8List bytes) =>
    bytes.length >= 4 &&
    bytes.length <= maxProductPhotoBytes &&
    bytes[0] == 0xff &&
    bytes[1] == 0xd8 &&
    bytes[bytes.length - 2] == 0xff &&
    bytes.last == 0xd9;

class ProductPhoto {
  ProductPhoto(this.bytes, this.capturedAt);

  final Uint8List bytes;
  final DateTime capturedAt;
}

Uint8List compressProductPhoto(Uint8List bytes) {
  final decoded = image.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Invalid photo');
  final oriented = image.bakeOrientation(decoded);
  // Copy only pixels so EXIF, GPS, XMP and other metadata are discarded.
  final pixels = image.Image(
    width: oriented.width,
    height: oriented.height,
    numChannels: 3,
  );
  image.compositeImage(pixels, oriented);
  for (final dimension in [maxProductPhotoDimension, 850, 680, 512, 384]) {
    final longest = pixels.width >= pixels.height
        ? pixels.width
        : pixels.height;
    final resized = longest <= dimension
        ? pixels
        : image.copyResize(
            pixels,
            width: pixels.width >= pixels.height ? dimension : null,
            height: pixels.height > pixels.width ? dimension : null,
            interpolation: image.Interpolation.average,
          );
    for (final quality in [88, 80, 72, 64, 56]) {
      final jpeg = image.encodeJpg(resized, quality: quality);
      if (isValidProductPhoto(jpeg)) return jpeg;
    }
  }
  throw const FormatException('Photo exceeds maximum size');
}
