import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'dart:convert' show jsonDecode;
import 'package:hotel_reservation_app/core/constants/app_config.dart';
import 'package:hotel_reservation_app/core/utils/exceptions.dart';

class CloudinaryService {
  final String _uploadPreset = AppConfig.cloudinaryUploadPreset;
  final String _apiUrl =
      'https://api.cloudinary.com/v1_1/${AppConfig.cloudinaryCloudName}/image/upload';

  /// Upload image to Cloudinary
  /// Returns the secure URL of the uploaded image
  Future<String> uploadImage(File imageFile) async {
    try {
      final uri = Uri.parse(_apiUrl);

      final request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = _uploadPreset;

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
        ),
      );

      final response = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException(message: 'Image upload timeout');
        },
      );

      if (response.statusCode == 200) {
        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);
        final jsonResponse = jsonDecode(responseString);

        if (jsonResponse['secure_url'] != null) {
          return jsonResponse['secure_url'] as String;
        } else {
          throw CloudinaryException(
            message: 'Failed to get secure URL from Cloudinary',
          );
        }
      } else {
        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);
        final jsonResponse = jsonDecode(responseString);

        throw CloudinaryException(
          message: jsonResponse['error']?['message'] ?? 'Upload failed',
        );
      }
    } on CloudinaryException {
      rethrow;
    } on TimeoutException {
      rethrow;
    } catch (e) {
      throw CloudinaryException(
        message: 'Error uploading image: ${e.toString()}',
      );
    }
  }

  /// Upload image bytes to Cloudinary (works on web and all platforms)
  /// Returns the secure URL of the uploaded image
  Future<String> uploadImageBytes(Uint8List imageBytes, String fileName) async {
    try {
      final uri = Uri.parse(_apiUrl);

      final request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = _uploadPreset;

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: fileName,
        ),
      );

      final response = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException(message: 'Image upload timeout');
        },
      );

      if (response.statusCode == 200) {
        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);
        final jsonResponse = jsonDecode(responseString);

        if (jsonResponse['secure_url'] != null) {
          return jsonResponse['secure_url'] as String;
        } else {
          throw CloudinaryException(
            message: 'Failed to get secure URL from Cloudinary',
          );
        }
      } else {
        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);
        final jsonResponse = jsonDecode(responseString);

        throw CloudinaryException(
          message: jsonResponse['error']?['message'] ?? 'Upload failed',
        );
      }
    } on CloudinaryException {
      rethrow;
    } on TimeoutException {
      rethrow;
    } catch (e) {
      throw CloudinaryException(
        message: 'Error uploading image: ${e.toString()}',
      );
    }
  }

  /// Delete image from Cloudinary
  Future<bool> deleteImage(String publicId) async {
    try {
      // Note: Deleting images requires API key, which should not be exposed
      // This example shows the concept - implement on backend
      return true;
    } catch (e) {
      throw CloudinaryException(
        message: 'Error deleting image: ${e.toString()}',
      );
    }
  }

  /// Optimize image URL with transformations
  String optimizeImageUrl(String imageUrl, {int width = 400, int quality = 80}) {
    if (!imageUrl.contains('cloudinary')) {
      return imageUrl;
    }

    try {
      // Insert transformation in the URL
      final parts = imageUrl.split('/upload/');
      if (parts.length == 2) {
        final transformation =
            'w_$width,q_$quality,f_auto,c_fill,g_auto';
        return '${parts[0]}/upload/$transformation/${parts[1]}';
      }
      return imageUrl;
    } catch (e) {
      return imageUrl;
    }
  }

  /// Get thumbnail URL
  String getThumbnailUrl(String imageUrl, {int width = 200}) {
    return optimizeImageUrl(imageUrl, width: width, quality: 60);
  }
}
