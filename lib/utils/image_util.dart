import 'dart:convert';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class ImageUtils {
  static Future<String?> compressAndConvertToBase64(XFile image) async {
    try {
      final bytes = await image.readAsBytes();
      final compressed = await FlutterImageCompress.compressWithList(
        bytes,
        minHeight: 800,
        minWidth: 800,
        quality: 80,
      );
      return base64Encode(compressed!);
    } catch (e) {
      print('Error compressing image: $e');
      return null;
    }
  }
}