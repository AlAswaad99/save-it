import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

abstract class ListingPhotoSource {
  Future<Uint8List?> takePhoto();

  Future<Uint8List?> chooseFromGallery();
}

class ImagePickerListingPhotoSource implements ListingPhotoSource {
  ImagePickerListingPhotoSource([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> takePhoto() => _read(ImageSource.camera);

  @override
  Future<Uint8List?> chooseFromGallery() => _read(ImageSource.gallery);

  Future<Uint8List?> _read(ImageSource source) async {
    final file = await _picker.pickImage(source: source);
    if (file == null) {
      return null;
    }
    return file.readAsBytes();
  }
}

final listingPhotoSourceProvider = Provider<ListingPhotoSource>(
  (ref) => ImagePickerListingPhotoSource(),
);
