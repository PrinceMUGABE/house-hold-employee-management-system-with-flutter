import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class ImageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload image and return download URL
 Future<String> uploadImage(File imageFile, String userId) async {
    try {
      final Reference storageRef = _storage
          .ref()
          .child('profile_images')
          .child(userId)
          .child('profile.jpg');

      final UploadTask uploadTask = storageRef.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  // Get image download URL by user ID
  Future<String> getImageUrl(String userId) async {
    try {
      final Reference storageRef = _storage
          .ref()
          .child('profile_images')
          .child(userId)
          .child('profile.jpg');

      return await storageRef.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to get image URL: $e');
    }
  }

  // Delete image
  Future<void> deleteImage(String userId) async {
    try {
      final Reference storageRef = _storage
          .ref()
          .child('profile_images')
          .child(userId)
          .child('profile.jpg');

      await storageRef.delete();
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }
}