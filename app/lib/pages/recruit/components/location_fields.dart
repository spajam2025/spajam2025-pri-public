import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:latlong2/latlong.dart';
import 'map_location_picker.dart';

class LocationFields extends HookWidget {
  const LocationFields({
    super.key,
    required this.latController,
    required this.longController,
    this.onLocationSelected,
  });
  final TextEditingController latController;
  final TextEditingController longController;
  final VoidCallback? onLocationSelected;

  @override
  Widget build(BuildContext context) {
    final selectedLocation = useState<LatLng?>(null);

    // 初期値の設定
    useEffect(() {
      if (latController.text.isNotEmpty && longController.text.isNotEmpty) {
        final lat = double.tryParse(latController.text);
        final lng = double.tryParse(longController.text);
        if (lat != null && lng != null) {
          selectedLocation.value = LatLng(lat, lng);
        }
      }
      return null;
    }, []);

    Future<void> selectFromMap() async {
      final result = await Navigator.of(context).push<LatLng>(
        MaterialPageRoute(
          builder: (context) => MapLocationPicker(
            initialLatitude: selectedLocation.value?.latitude,
            initialLongitude: selectedLocation.value?.longitude,
          ),
        ),
      );

      if (result != null) {
        selectedLocation.value = result;
        latController.text = result.latitude.toString();
        longController.text = result.longitude.toString();
        onLocationSelected?.call();
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '場所',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (selectedLocation.value != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '緯度: ${selectedLocation.value!.latitude.toStringAsFixed(6)}',
                            style: const TextStyle(fontSize: 14),
                          ),
                          Text(
                            '経度: ${selectedLocation.value!.longitude.toStringAsFixed(6)}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: selectFromMap,
                icon: Icon(
                  selectedLocation.value == null
                      ? Icons.add_location
                      : Icons.edit_location,
                ),
                label: Text(selectedLocation.value == null ? '場所を選択' : '場所を変更'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            if (selectedLocation.value == null)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  '※場所を選択してください',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
