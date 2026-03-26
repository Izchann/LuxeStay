import 'dart:io';
import '../datasources/services/cloudinary_service.dart';

abstract class ImageRepository {
  Future<String> uploadImage(File imageFile);
  String optimizeImageUrl(String imageUrl, {int width});
  String getThumbnailUrl(String imageUrl);
}

class ImageRepositoryImpl implements ImageRepository {
  final CloudinaryService _cloudinaryService;

  ImageRepositoryImpl(this._cloudinaryService);

  @override
  Future<String> uploadImage(File imageFile) async {
    return await _cloudinaryService.uploadImage(imageFile);
  }

  @override
  String optimizeImageUrl(String imageUrl, {int width = 400}) {
    return _cloudinaryService.optimizeImageUrl(imageUrl, width: width);
  }

  @override
  String getThumbnailUrl(String imageUrl) {
    return _cloudinaryService.getThumbnailUrl(imageUrl);
  }
}
