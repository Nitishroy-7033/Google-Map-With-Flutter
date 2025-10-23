import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../controllers/map_controller.dart';

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  @override
  Widget build(BuildContext context) {
    final mapController = Get.put(MapController());

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: mapController.toggleMapType,
        child: const Icon(Icons.map),
      ),
      body: Obx(
        () => GoogleMap(
          mapType: mapController.currentMapType.value,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          compassEnabled: true,
          zoomControlsEnabled: false,
          buildingsEnabled: true,
          onMapCreated: (GoogleMapController controller) {
            mapController.mapController.complete(controller);
          },
          initialCameraPosition: CameraPosition(
            target: mapController.center,
            zoom: 14.0,
          ),
          markers: mapController.markers.value,
        ),
      ),
    );
  }
}
