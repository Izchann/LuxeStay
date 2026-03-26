import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/room_entity.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/favorites_bloc.dart';

class RoomCard extends StatefulWidget {
  final RoomEntity room;
  final VoidCallback? onTap;
  final VoidCallback? onBookTap;

  const RoomCard({
    super.key,
    required this.room,
    this.onTap,
    this.onBookTap,
  });

  @override
  State<RoomCard> createState() => _RoomCardState();
}

class _RoomCardState extends State<RoomCard> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final userId = authState is AuthSuccess ? authState.user.id : null;

        return BlocBuilder<FavoritesBloc, FavoritesState>(
          builder: (context, favoritesState) {
            final isFavorite = favoritesState is FavoritesLoaded &&
                userId != null &&
                favoritesState.isFavorite(widget.room.id);

            return GestureDetector(
              onTap: widget.onTap,
              child: Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image with favorite button
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(AppDimensions.radiusLg),
                            topRight: Radius.circular(AppDimensions.radiusLg),
                          ),
                          child: widget.room.imageUrls.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: widget.room.imageUrls.first,
                                  height: 120,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    height: 120,
                                    color: AppColors.neutral200,
                                    child: const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    height: 120,
                                    color: AppColors.neutral200,
                                    child: const Center(
                                      child: Icon(Icons.image_not_supported),
                                    ),
                                  ),
                                )
                              : Container(
                                  height: 120,
                                  color: AppColors.neutral200,
                                  child: const Center(
                                    child: Icon(Icons.image, size: 40),
                                  ),
                                ),
                        ),
                        // Favorite button
                        if (userId != null)
                          Positioned(
                            top: AppDimensions.paddingSm,
                            right: AppDimensions.paddingSm,
                            child: GestureDetector(
                              onTap: () {
                                context.read<FavoritesBloc>().add(
                                      FavoritesToggleEvent(userId, widget.room.id),
                                    );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFavorite ? Icons.favorite : Icons.favorite_border,
                                  color: isFavorite ? Colors.red : AppColors.neutral600,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    // Content
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(AppDimensions.paddingMd),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              widget.room.name,
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),

                            // Type
                            Text(
                              widget.room.type,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),

                            // Room Info
                            Row(
                              children: [
                                const Icon(Icons.person, size: 14, color: AppColors.textTertiary),
                                const SizedBox(width: 4),
                                Text(
                                  '${widget.room.capacity}',
                                  style:
                                      Theme.of(context).textTheme.labelSmall,
                                ),
                                const SizedBox(width: 12),
                                const Icon(Icons.bed, size: 14, color: AppColors.textTertiary),
                                const SizedBox(width: 4),
                                Text(
                                  '${widget.room.beds}',
                                  style:
                                      Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                            const Spacer(),

                            // Price and Button
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '₱${widget.room.pricePerNight.toStringAsFixed(0)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      'per night',
                                      style:
                                          Theme.of(context).textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 36,
                                  width: 36,
                                  child: ElevatedButton(
                                    onPressed: widget.onBookTap,
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                    ),
                                    child: const Icon(Icons.arrow_forward, size: 18),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
