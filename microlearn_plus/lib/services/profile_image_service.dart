import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ProfileImageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickImageFromGallery() async {
    return _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1200,
    );
  }

  Future<String> uploadProfileImage({
    required User user,
    required XFile imageFile,
  }) async {
    final Uint8List bytes = await imageFile.readAsBytes();

    final ref = _storage
        .ref()
        .child('profile_photos')
        .child(user.uid)
        .child('avatar.jpg');

    final metadata = SettableMetadata(
      contentType: 'image/jpeg',
      customMetadata: {'uid': user.uid},
    );

    await ref.putData(bytes, metadata);

    return ref.getDownloadURL();
  }
}
