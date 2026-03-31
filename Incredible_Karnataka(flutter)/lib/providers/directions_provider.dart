import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class DirectionsProvider extends ChangeNotifier {
  List<LatLng> _routePoints = [];
  List<Map<String, dynamic>> _steps = [];
  bool _isLoading = false;
  String? _error;

  List<LatLng> get routePoints => _routePoints;
  List<Map<String, dynamic>> get steps => _steps;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchDirections(LatLng origin, LatLng destination) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final originStr = "${origin.longitude},${origin.latitude}";
    final destStr = "${destination.longitude},${destination.latitude}";
    
    // Note: localhost:3000 works for web/desktop. For Android Emulator use 10.0.2.2:3000
    final url = Uri.parse("http://127.0.0.1:3001/api/directions?origin=$originStr&destination=$destStr");

    debugPrint("Fetching directions: $url");

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      debugPrint("Response status: ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint("Successfully fetched route points: ${data['geometry']['coordinates']?.length}");
        
        // Parse geometry (GeoJSON LineString)
        final List coordinates = data['geometry']['coordinates'];
        _routePoints = coordinates.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
        
        // Parse steps
        _steps = List<Map<String, dynamic>>.from(data['steps']);
        
        _isLoading = false;
        debugPrint("Directions fetched successfully.");
        notifyListeners();
      } else {
        _error = "Backend Error: ${response.statusCode}";
        _isLoading = false;
        debugPrint("Error fetching directions: ${_error}");
        notifyListeners();
      }
    } catch (e) {
      _error = "Could not connect to backend. Make sure the Node.js server is running.";
      _isLoading = false;
      debugPrint("Exception during directions fetch: $e");
      notifyListeners();
    }
  }

  void clearRoute() {
    _routePoints = [];
    _steps = [];
    _error = null;
    notifyListeners();
  }
}
