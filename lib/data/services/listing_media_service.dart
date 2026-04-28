import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class ListingMediaService {
  final FirebaseStorage _storage;

  ListingMediaService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  Future<List<String>> uploadListingImages({
    required String dealershipId,
    required String listingId,
    required List<XFile> files,
    ValueChanged<double>? onProgress,
  }) async {
    if (files.isEmpty) return const <String>[];

    final urls = <String>[];
    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      final extension =
          file.name.contains('.') ? file.name.split('.').last.toLowerCase() : 'jpg';
      final ref = _storage
          .ref()
          .child('listings')
          .child(dealershipId)
          .child(listingId)
          .child('${DateTime.now().microsecondsSinceEpoch}_$i.$extension');

      final bytes = await file.readAsBytes();
      final task = ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/$extension'),
      );

      await task.whenComplete(() {});
      final url = await ref.getDownloadURL();
      urls.add(url);
      onProgress?.call((i + 1) / files.length);
    }
    return urls;
  }
}
