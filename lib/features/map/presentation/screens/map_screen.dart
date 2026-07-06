import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/models/app_models.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/providers/app_providers.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';

/// Carte interactive avec marqueurs et filtres par catégorie.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  PlaceCategory? _filterCategory;

  static const _tunisCenter = LatLng(36.8065, 10.1815);

  @override
  Widget build(BuildContext context) {
    final placesAsync = ref.watch(mapPlacesProvider);
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const ExpituniHeader(),
            SizedBox(
              height: 48,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: PlaceCategory.values.take(6).map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat.firestoreValue),
                        selected: _filterCategory == cat,
                        selectedColor: AppColors.navHighlight,
                        onSelected: (v) {
                          setState(() => _filterCategory = v ? cat : null);
                          AppFeedback.snack(
                            context,
                            v ? 'Filtre : ${cat.firestoreValue}' : 'Toutes les catégories',
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            Expanded(
              child: placesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                error: (_, __) => const Center(
                  child: Text('Carte indisponible — ajoutez la clé API Google Maps'),
                ),
                data: (places) {
                  final filtered = _filterCategory == null
                      ? places
                      : places.where((p) => p.category == _filterCategory).toList();
                  final markers = filtered
                      .where((p) => p.geo != null)
                      .map(
                        (p) => Marker(
                          markerId: MarkerId(p.id),
                          position: LatLng(p.geo!.latitude, p.geo!.longitude),
                          infoWindow: InfoWindow(
                            title: p.localizedName(locale),
                            snippet: p.city,
                          ),
                          onTap: () => context.push('/place/${p.id}'),
                        ),
                      )
                      .toSet();

                  return GoogleMap(
                    initialCameraPosition: const CameraPosition(target: _tunisCenter, zoom: 7),
                    markers: markers,
                    myLocationEnabled: true,
                    onMapCreated: (_) {},
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
