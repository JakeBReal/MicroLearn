import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class LessonMediaService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickThumbnailFromGallery() async {
    return _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1600,
    );
  }

  Future<XFile?> pickVideoFromGallery() async {
    return _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 10),
    );
  }

  Future<String> uploadThumbnail({
    required String lessonFolder,
    required XFile imageFile,
  }) async {
    final Uint8List bytes = await imageFile.readAsBytes();

    final ref = _storage
        .ref()
        .child('lesson_media')
        .child(lessonFolder)
        .child('thumbnail.jpg');

    final metadata = SettableMetadata(
      contentType: 'image/jpeg',
    );

    await ref.putData(bytes, metadata);
    return ref.getDownloadURL();
  }

  Future<String> uploadVideo({
    required String lessonFolder,
    required XFile videoFile,
  }) async {
    final Uint8List bytes = await videoFile.readAsBytes();

    final ref = _storage
        .ref()
        .child('lesson_media')
        .child(lessonFolder)
        .child('video.mp4');

    final metadata = SettableMetadata(
      contentType: 'video/mp4',
    );

    await ref.putData(bytes, metadata);
    return ref.getDownloadURL();
  }
}