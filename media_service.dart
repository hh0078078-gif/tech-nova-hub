import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickAndEncodeImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (picked == null) return null;

    final rawBytes = await picked.readAsBytes();
    final compressedBytes = await _compressBytes(rawBytes);
    return base64Encode(compressedBytes);
  }

  Future<Uint8List> _compressBytes(Uint8List bytes) async {
    try {
      final result = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 900,
        minHeight: 900,
        quality: 75,
        format: CompressFormat.jpeg,
      );
      return result.isNotEmpty ? result : bytes;
    } catch (_) {
      return bytes;
    }
  }

  static Uint8List? decodeBase64(String? base64Str) {
    if (base64Str == null || base64Str.trim().isEmpty) return null;
    try {
      return base64Decode(base64Str);
    } catch (_) {
      return null;
    }
  }
}
