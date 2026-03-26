import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:hotel_reservation_app/presentation/bloc/room_bloc.dart';
import 'package:hotel_reservation_app/domain/entities/room_entity.dart';
import 'package:hotel_reservation_app/data/datasources/services/cloudinary_service.dart';

class RoomManagementScreen extends StatefulWidget {
  const RoomManagementScreen({super.key});

  @override
  State<RoomManagementScreen> createState() => _RoomManagementScreenState();
}

class _RoomManagementScreenState extends State<RoomManagementScreen> {
  @override
  void initState() {
    super.initState();
    context.read<RoomBloc>().add(const RoomFetchAllEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRoomDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<RoomBloc, RoomState>(
        builder: (context, state) {
          if (state is RoomLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is RoomFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<RoomBloc>().add(const RoomFetchAllEvent()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is RoomsLoaded) {
            final rooms = state.rooms;

            if (rooms.isEmpty) {
              return const Center(
                child: Text('No rooms available. Add one to get started.'),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: rooms.length,
              itemBuilder: (context, index) {
                final room = rooms[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: room.imageUrls.isNotEmpty
                        ? Image.network(
                            room.imageUrls[0],
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey[300],
                                child: const Icon(Icons.broken_image),
                              );
                            },
                          )
                        : Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image),
                          ),
                    title: Text(room.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('Price: \$${room.pricePerNight}/night'),
                        Text('Capacity: ${room.capacity} guests'),
                        Text(
                          'Status: ${room.isAvailable ? 'Available' : 'Unavailable'}',
                          style: TextStyle(
                            color: room.isAvailable ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            room.isAvailable ? Icons.check_circle : Icons.cancel,
                            color: room.isAvailable ? Colors.green : Colors.red,
                          ),
                          tooltip: room.isAvailable ? 'Mark as unavailable' : 'Mark as available',
                          onPressed: () {
                            context.read<RoomBloc>().add(
                              RoomUpdateAvailabilityEvent(room.id, !room.isAvailable),
                            );
                          },
                        ),
                        PopupMenuButton(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showEditRoomDialog(context, room);
                            } else if (value == 'delete') {
                              _showDeleteConfirmation(context, room.id);
                            }
                          },
                          itemBuilder: (BuildContext context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          return const Center(child: Text('No data'));
        },
      ),
    );
  }

  void _showAddRoomDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => _RoomFormDialog(
        onSubmit: (name, price, capacity, description, beds, bathrooms, imageFile) {
          _createRoom(context, name, price, capacity, description, beds, bathrooms, imageFile);
          Navigator.pop(dialogContext);
        },
        cloudinaryService: CloudinaryService(),
      ),
    );
  }

  void _showEditRoomDialog(BuildContext context, RoomEntity room) {
    showDialog(
      context: context,
      builder: (dialogContext) => _RoomFormDialog(
        initialName: room.name,
        initialPrice: room.pricePerNight.toString(),
        initialCapacity: room.capacity.toString(),
        initialDescription: room.description,
        initialBeds: room.beds.toString(),
        initialBathrooms: room.bathrooms.toString(),
        onSubmit: (name, price, capacity, description, beds, bathrooms, imageFile) {
          _updateRoom(context, room.id, name, price, capacity, description, beds, bathrooms, imageFile, room.imageUrls, room.isAvailable);
          Navigator.pop(dialogContext);
        },
        cloudinaryService: CloudinaryService(),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String roomId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Room'),
        content: const Text('Are you sure you want to delete this room?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<RoomBloc>().add(RoomDeleteEvent(roomId));
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Room deleted successfully')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _createRoom(
    BuildContext context,
    String name,
    String price,
    String capacity,
    String description,
    String beds,
    String bathrooms,
    XFile? imageFile,
  ) async {
    try {
      List<String> imageUrls = const [];

      if (imageFile != null) {
        final cloudinaryService = CloudinaryService();
        final imageUrl = await _uploadImage(imageFile, cloudinaryService);
        imageUrls = [imageUrl];
      }

      final room = RoomEntity(
        id: '',
        name: name,
        description: description,
        pricePerNight: double.parse(price),
        capacity: int.parse(capacity),
        beds: int.parse(beds),
        bathrooms: int.parse(bathrooms),
        type: 'standard',
        imageUrls: imageUrls,
        isAvailable: true,
        amenities: const [],
        rating: 0.0,
        reviewCount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (mounted && context.mounted) {
        context.read<RoomBloc>().add(RoomCreateEvent(room));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Room created successfully')),
        );
      }
    } catch (e) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _updateRoom(
    BuildContext context,
    String roomId,
    String name,
    String price,
    String capacity,
    String description,
    String beds,
    String bathrooms,
    XFile? imageFile,
    List<String> existingImages,
    bool isAvailable,
  ) async {
    try {
      List<String> imageUrls = existingImages;

      if (imageFile != null) {
        final cloudinaryService = CloudinaryService();
        final imageUrl = await _uploadImage(imageFile, cloudinaryService);
        imageUrls = [imageUrl, ...existingImages];
      }

      final room = RoomEntity(
        id: roomId,
        name: name,
        description: description,
        pricePerNight: double.parse(price),
        capacity: int.parse(capacity),
        beds: int.parse(beds),
        bathrooms: int.parse(bathrooms),
        type: 'standard',
        imageUrls: imageUrls,
        isAvailable: isAvailable,
        amenities: const [],
        rating: 0.0,
        reviewCount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (mounted && context.mounted) {
        context.read<RoomBloc>().add(RoomUpdateEvent(roomId, room));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Room updated successfully')),
        );
      }
    } catch (e) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<String> _uploadImage(XFile imageFile, CloudinaryService cloudinaryService) async {
    try {
      final bytes = await imageFile.readAsBytes();
      
      // Create a temporary file-like object
      // For web, we'll send bytes directly via http to Cloudinary
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${imageFile.name}';
      
      // Upload using CloudinaryService
      final url = await cloudinaryService.uploadImageBytes(bytes, fileName);
      return url;
    } catch (e) {
      throw Exception('Failed to upload image: ${e.toString()}');
    }
  }
}

class _RoomFormDialog extends StatefulWidget {
  final String? initialName;
  final String? initialPrice;
  final String? initialCapacity;
  final String? initialDescription;
  final String? initialBeds;
  final String? initialBathrooms;
  final CloudinaryService cloudinaryService;
  final void Function(String name, String price, String capacity,
      String description, String beds, String bathrooms, XFile? imageFile) onSubmit;

  const _RoomFormDialog({
    this.initialName,
    this.initialPrice,
    this.initialCapacity,
    this.initialDescription,
    this.initialBeds,
    this.initialBathrooms,
    required this.onSubmit,
    required this.cloudinaryService,
  });

  @override
  State<_RoomFormDialog> createState() => _RoomFormDialogState();
}

class _RoomFormDialogState extends State<_RoomFormDialog> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _capacityController;
  late TextEditingController _descriptionController;
  late TextEditingController _bedsController;
  late TextEditingController _bathroomsController;
  XFile? _selectedImage;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _priceController = TextEditingController(text: widget.initialPrice ?? '');
    _capacityController =
        TextEditingController(text: widget.initialCapacity ?? '');
    _descriptionController =
        TextEditingController(text: widget.initialDescription ?? '');
    _bedsController = TextEditingController(text: widget.initialBeds ?? '1');
    _bathroomsController = TextEditingController(text: widget.initialBathrooms ?? '1');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _capacityController.dispose();
    _descriptionController.dispose();
    _bedsController.dispose();
    _bathroomsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImage = pickedFile;
        });
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialName != null ? 'Edit Room' : 'Add New Room'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Room Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Price per Night (\$)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(7),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _capacityController,
              decoration: const InputDecoration(
                labelText: 'Guest Capacity',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bedsController,
              decoration: const InputDecoration(
                labelText: 'Number of Beds',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bathroomsController,
              decoration: const InputDecoration(
                labelText: 'Number of Bathrooms',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[100],
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: FutureBuilder<Uint8List>(
                          future: _selectedImage!.readAsBytes(),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              return Image.memory(
                                snapshot.data!,
                                fit: BoxFit.cover,
                              );
                            }
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image, size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Tap to select image'),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameController.text.isEmpty ||
                _priceController.text.isEmpty ||
                _capacityController.text.isEmpty ||
                _bedsController.text.isEmpty ||
                _bathroomsController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please fill all required fields')),
              );
              return;
            }

            final price = int.tryParse(_priceController.text);
            final capacity = int.tryParse(_capacityController.text);
            final beds = int.tryParse(_bedsController.text);
            final bathrooms = int.tryParse(_bathroomsController.text);

            if (price == null || price <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter a valid numeric price.')),
              );
              return;
            }
            if (capacity == null || capacity <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter a valid numeric capacity.')),
              );
              return;
            }
            if (beds == null || beds <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter a valid numeric number of beds.')),
              );
              return;
            }
            if (bathrooms == null || bathrooms <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter a valid numeric number of bathrooms.')),
              );
              return;
            }

            widget.onSubmit(
              _nameController.text,
              price.toString(),
              capacity.toString(),
              _descriptionController.text,
              beds.toString(),
              bathrooms.toString(),
              _selectedImage,
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
