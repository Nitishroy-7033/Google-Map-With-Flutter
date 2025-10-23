import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MapController extends GetxController {
  final Completer<GoogleMapController> mapController = Completer();
  final Rx<MapType> currentMapType = MapType.normal.obs;
  final LatLng center = const LatLng(24.7914, 85.0002); // Gaya, Bihar
  final RxSet<Marker> markers = <Marker>{}.obs;

  late BitmapDescriptor customIcon;

  @override
  void onInit() {
    super.onInit();
    _loadCustomMarker();
  }

  /// Load custom marker icon
  Future<void> _loadCustomMarker() async {
    // Load image bytes
    final ByteData data = await rootBundle.load('assets/marker.jpg');
    final ui.Codec codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: 80, // 👈 adjust this
      targetHeight: 80, // 👈
    );
    final ui.FrameInfo fi = await codec.getNextFrame();
    final Uint8List resizedBytes = (await fi.image.toByteData(
      format: ui.ImageByteFormat.png,
    ))!.buffer.asUint8List();

    customIcon = BitmapDescriptor.fromBytes(resizedBytes);

    _initializeMarkers();
  }

  Future<void> openGoogleMapsDirections(LatLng target) async {
    final Uri googleMapsUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${target.latitude},${target.longitude}&travelmode=driving',
    );

    try {
      await launchUrl(
        googleMapsUri,
        mode: LaunchMode
            .externalApplication, // open in Google Maps app or browser
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Could not open Google Maps',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Add styled custom markers
  void _initializeMarkers() {
    markers.addAll([
      Marker(
        markerId: const MarkerId('gaya_1'),
        position: const LatLng(24.7914, 85.0002),
        icon: customIcon,
        infoWindow: const InfoWindow(title: 'Gaya Junction'),
        onTap: () =>
            _onMarkerTap('Gaya Junction', const LatLng(24.7914, 85.0002)),
      ),
      Marker(
        markerId: const MarkerId('gaya_2'),
        position: const LatLng(24.7805, 84.9817),
        icon: customIcon,
        infoWindow: const InfoWindow(title: 'Bodh Gaya'),
        onTap: () =>
            _onMarkerTap('Gaya Junction', const LatLng(24.7805, 84.9817)),
      ),
      Marker(
        markerId: const MarkerId('gaya_3'),
        position: const LatLng(24.7992, 85.0036),
        icon: customIcon,
        infoWindow: const InfoWindow(title: 'Vishnupad Temple'),
        onTap: () =>
            _onMarkerTap('Gaya Junction', const LatLng(24.7992, 85.0036)),
      ),
    ]);
  }

  void _onMarkerTap(String title, LatLng position) {
    // Optional: show snackbar
    Get.snackbar(
      'Navigating to',
      title,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );

    // Open Google Maps with directions
    openGoogleMapsDirections(position);
  }

  void toggleMapType() {
    currentMapType.value = currentMapType.value == MapType.normal
        ? MapType.satellite
        : MapType.normal;
  }

  Future<void> moveToLocation(LatLng target, {double zoom = 14.0}) async {
    final controller = await mapController.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: target, zoom: zoom),
      ),
    );
  }

  /// OPTIONAL: Convert a custom Flutter widget to a bitmap for dynamic marker designs
  Future<BitmapDescriptor> _createCustomMarker(String title) async {
    final pictureRecorder = ui.PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = Colors.white;
    final radius = 20.0;

    // Draw custom marker box
    final rect = Rect.fromLTWH(0, 0, 200, 80);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(rrect, paint);

    // Draw border
    final borderPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRRect(rrect, borderPaint);

    // Draw text
    final textPainter = TextPainter(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    textPainter.layout(minWidth: 0, maxWidth: 200);
    textPainter.paint(canvas, const Offset(20, 25));

    // Convert to image
    final image = await pictureRecorder.endRecording().toImage(200, 80);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(bytes);
  }
}
