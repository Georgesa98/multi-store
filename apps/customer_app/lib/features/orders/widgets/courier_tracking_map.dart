import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// خريطة مبسّطة لموقع المندوب وعنوان التسليم (OpenStreetMap).
class CourierTrackingMap extends StatelessWidget {
  const CourierTrackingMap({
    super.key,
    required this.courierLat,
    required this.courierLng,
    required this.destinationLat,
    required this.destinationLng,
  });

  final double? courierLat;
  final double? courierLng;
  final double? destinationLat;
  final double? destinationLng;

  static const _fallback = LatLng(33.5138, 36.2765);

  LatLng? get _courier {
    if (courierLat == null || courierLng == null) return null;
    return LatLng(courierLat!, courierLng!);
  }

  LatLng? get _destination {
    if (destinationLat == null || destinationLng == null) return null;
    return LatLng(destinationLat!, destinationLng!);
  }

  LatLng get _center {
    final courier = _courier;
    final destination = _destination;
    if (courier != null && destination != null) {
      return LatLng(
        (courier.latitude + destination.latitude) / 2,
        (courier.longitude + destination.longitude) / 2,
      );
    }
    return courier ?? destination ?? _fallback;
  }

  double get _zoom {
    if (_courier != null && _destination != null) return 13.5;
    if (_courier != null || _destination != null) return 14.5;
    return 12;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final markers = <Marker>[];

    final destination = _destination;
    if (destination != null) {
      markers.add(
        Marker(
          point: destination,
          width: 36,
          height: 36,
          child: Icon(
            Icons.home_rounded,
            color: theme.colorScheme.primary,
            size: 32,
          ),
        ),
      );
    }

    final courier = _courier;
    if (courier != null) {
      markers.add(
        Marker(
          point: courier,
          width: 40,
          height: 40,
          child: Icon(
            Icons.delivery_dining,
            color: theme.colorScheme.tertiary,
            size: 36,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 200,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: _center,
            initialZoom: _zoom,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.multistore.customer_app',
            ),
            if (markers.isNotEmpty) MarkerLayer(markers: markers),
          ],
        ),
      ),
    );
  }
}