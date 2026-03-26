import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/image_repository.dart';
import '../../core/utils/exceptions.dart';

// Events
abstract class ImageEvent extends Equatable {
  const ImageEvent();

  @override
  List<Object?> get props => [];
}

class ImageUploadEvent extends ImageEvent {
  final File imageFile;

  const ImageUploadEvent(this.imageFile);

  @override
  List<Object?> get props => [imageFile];
}

// States
abstract class ImageState extends Equatable {
  const ImageState();

  @override
  List<Object?> get props => [];
}

class ImageInitial extends ImageState {
  const ImageInitial();
}

class ImageLoading extends ImageState {
  const ImageLoading();
}

class ImageLoaded extends ImageState {
  final String imageUrl;

  const ImageLoaded(this.imageUrl);

  @override
  List<Object?> get props => [imageUrl];
}

class ImageFailure extends ImageState {
  final String message;

  const ImageFailure(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class ImageBloc extends Bloc<ImageEvent, ImageState> {
  final ImageRepository _imageRepository;

  ImageBloc(this._imageRepository) : super(const ImageInitial()) {
    on<ImageUploadEvent>(_onUpload);
  }

  Future<void> _onUpload(
    ImageUploadEvent event,
    Emitter<ImageState> emit,
  ) async {
    emit(const ImageLoading());
    try {
      final imageUrl = await _imageRepository.uploadImage(event.imageFile);
      emit(ImageLoaded(imageUrl));
    } on CloudinaryException catch (e) {
      emit(ImageFailure(e.message));
    } on AppException catch (e) {
      emit(ImageFailure(e.message));
    } catch (e) {
      emit(ImageFailure(e.toString()));
    }
  }
}
