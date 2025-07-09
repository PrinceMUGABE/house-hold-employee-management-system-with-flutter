import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class ImageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadImage(File imageFile, String userId) async {
    try {
      // Create a unique filename with timestamp
      final String fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final Reference storageRef = _storage.ref()
          .child('profile_images')
          .child(userId)
          .child(fileName);

      // Upload the file
      final UploadTask uploadTask = storageRef.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;
      
      // Get the download URL
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Image upload error: $e');
      throw Exception('Failed to upload image. Please try again.');
    }
  }

  Future<void> deleteOldImage(String? imageUrl) async {
    if (imageUrl == null) return;
    
    try {
      final Reference storageRef = _storage.refFromURL(imageUrl);
      await storageRef.delete();
    } catch (e) {
      print('Error deleting old image: $e');
      // Don't throw, as we don't want to block the user if deletion fails
    }
  }
}