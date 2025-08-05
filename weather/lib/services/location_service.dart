import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  // Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // Check location permission
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  // Request location permission
  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  // Get current position
  Future<Position?> getCurrentPosition() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Location services are disabled');
        return null;
      }

      // Check permission
      LocationPermission permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        print('Location permission denied, requesting permission...');
        permission = await requestPermission();
        if (permission == LocationPermission.denied) {
          print('Location permission still denied after request');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Location permissions are permanently denied');
        return null;
      }

      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        try {
          // Get current position with shorter timeout and lower accuracy for faster response
          return await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 5),
          );
        } catch (timeoutError) {
          print('Location timeout, trying with last known position...');
          try {
            // Try to get last known position as fallback
            return await Geolocator.getLastKnownPosition();
          } catch (lastKnownError) {
            print('Failed to get last known position: $lastKnownError');
            return null;
          }
        }
      }
      
      return null;
    } catch (e) {
      print('Error getting current position: $e');
      return null;
    }
  }

  // Request location permission using permission_handler
  Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }
} 