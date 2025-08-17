import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapLocationPicker extends HookWidget {
  const MapLocationPicker({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
  });

  final double? initialLatitude;
  final double? initialLongitude;

  @override
  Widget build(BuildContext context) {
    final mapController = useMemoized(() => MapController());
    final selectedLocation = useState<LatLng?>(null);
    final markers = useState<List<Marker>>([]);

    // 初期値の設定
    useEffect(() {
      if (initialLatitude != null && initialLongitude != null) {
        final location = LatLng(initialLatitude!, initialLongitude!);
        selectedLocation.value = location;
        markers.value = [
          Marker(
            point: location,
            width: 40,
            height: 40,
            child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
          ),
        ];
      }
      return null;
    }, []);

    void handleTap(TapPosition tapPosition, LatLng location) {
      selectedLocation.value = location;
      markers.value = [
        Marker(
          point: location,
          width: 40,
          height: 40,
          child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
        ),
      ];
    }

    final initialPosition =
        selectedLocation.value ?? const LatLng(35.6762, 139.6503); // 東京駅をデフォルトに

    return Scaffold(
      appBar: AppBar(
        title: const Text('場所を選択'),
        actions: [
          TextButton(
            onPressed: selectedLocation.value != null
                ? () => Navigator.of(context).pop(selectedLocation.value)
                : null,
            child: const Text(
              '選択',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: initialPosition,
              initialZoom: 14,
              onTap: handleTap,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.app',
              ),
              MarkerLayer(markers: markers.value),
            ],
          ),
          if (selectedLocation.value != null)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '選択した位置',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '緯度: ${selectedLocation.value!.latitude.toStringAsFixed(6)}',
                      ),
                      Text(
                        '経度: ${selectedLocation.value!.longitude.toStringAsFixed(6)}',
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
