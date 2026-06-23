import 'package:flutter/material.dart';
import '../../../core/core.dart';
import '../models/store_pin.dart';
import '../models/travel_info.dart';
import 'divider.dart';
import 'travel_chip.dart';

class StoreCard extends StatelessWidget {
  final StorePin pin;
  final bool isFetchingTravel;
  final VoidCallback onClose;

  const StoreCard({
    super.key,
    required this.pin,
    required this.isFetchingTravel,
    required this.onClose,
  });

  String _formatMinutes(int minutes) {
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}min';
  }

  String _formatDistance(double km) {
    return km < 1
        ? '${(km * 1000).toStringAsFixed(0)} m'
        : '${km.toStringAsFixed(1)} km';
  }

  @override
  Widget build(BuildContext context) {
    final store = pin.store;
    final travel = pin.travelInfo;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Store header
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            child: Row(
              children: [
                // Logo
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.background,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                    image: store.gravatar.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(store.gravatar),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: store.gravatar.isEmpty
                      ? Icon(
                          Icons.store,
                          color: AppColors.primary,
                          size: AppDimensions.iconL,
                        )
                      : null,
                ),
                const SizedBox(width: AppDimensions.paddingM),

                // Name + address
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.storeName,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (store.address.city.isNotEmpty)
                        Text(
                          store.address.fullAddress,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (store.phone.isNotEmpty)
                        Row(
                          children: [
                            Icon(
                              Icons.phone,
                              size: AppDimensions.iconS,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              store.phone,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                IconButton(
                  icon: Icon(
                    Icons.close,
                    size: AppDimensions.iconM,
                  ),
                  onPressed: onClose,
                  color: AppColors.textSecondary,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),

          // Travel info row
          Container(
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(AppDimensions.radiusL),
                bottomRight: Radius.circular(AppDimensions.radiusL),
              ),
              border: Border(
                top: BorderSide(
                  color: AppColors.primary.withValues(alpha: 0.1),
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.paddingM,
              horizontal: AppDimensions.paddingL,
            ),
            child: isFetchingTravel
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Calcul du trajet…',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  )
                : travel == null
                    ? Text(
                        'Trajet indisponible',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Distance
                          TravelChip(
                            icon: Icons.straighten,
                            label: _formatDistance(travel.distanceKm),
                            sublabel: 'Distance',
                            color: AppColors.textSecondary,
                          ),
                          const DividerWidget(),
                          // Car
                          TravelChip(
                            icon: Icons.directions_car,
                            label: _formatMinutes(travel.drivingMinutes),
                            sublabel: 'En voiture',
                            color: Colors.orange,
                          ),
                          const DividerWidget(),
                          // Walking
                          TravelChip(
                            icon: Icons.directions_walk,
                            label: _formatMinutes(travel.walkingMinutes),
                            sublabel: 'À pied',
                            color: AppColors.primary,
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}