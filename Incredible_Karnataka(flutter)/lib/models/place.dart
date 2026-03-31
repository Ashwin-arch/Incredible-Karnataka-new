import 'package:latlong2/latlong.dart';

class Place {
  final int? id;
  final String name;
  final String category;
  final String location;
  final String? district;
  final String? distance;
  final double? rating;
  final int? authenticity;
  final int? popularity;
  final String description;
  final String? detailedDescription;
  final List<String> tags;
  final List<String> highlights;
  final List<String> nearbyAttractions;
  final String? imageUrl;
  final String? videoUrl;
  final String? googleMapsLink;
  final String? tourismType;
  final double? latitude;
  final double? longitude;
  String? dynamicDistance;
  double? distanceInKm;

  Place({
    this.id,
    required this.name,
    required this.category,
    required this.location,
    this.district,
    this.distance,
    this.rating,
    this.authenticity,
    this.popularity,
    required this.description,
    this.detailedDescription,
    this.tags = const [],
    this.highlights = const [],
    this.nearbyAttractions = const [],
    this.imageUrl,
    this.videoUrl,
    this.googleMapsLink,
    this.tourismType,
    this.latitude,
    this.longitude,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    // Handle both formats (Main PLACES and GeoJSON Features)
    final props = json['properties'] ?? json;
    final geom = json['geometry'];
    
    return Place(
      id: props['id'],
      name: props['name'],
      category: props['category'],
      location: props['location'] ?? props['district'] ?? '',
      district: props['district'],
      distance: props['distance'],
      rating: props['rating']?.toDouble(),
      authenticity: props['authenticity'],
      popularity: props['popularity'],
      description: props['description'] ?? props['desc'] ?? '',
      detailedDescription: props['detailed_description'],
      tags: List<String>.from(props['tags'] ?? []),
      highlights: List<String>.from(props['highlights'] ?? []),
      nearbyAttractions: List<String>.from(props['nearby_attractions'] ?? []),
      imageUrl: _sanitizeImageUrl(props['image_url']),
      videoUrl: props['video_url'],
      googleMapsLink: props['google_maps_link'],
      tourismType: props['tourism_type'],
      latitude: geom != null ? geom['coordinates'][1].toDouble() : null,
      longitude: geom != null ? geom['coordinates'][0].toDouble() : null,
    );
  }

  void calculateDistance(LatLng userPosition) {
    if (latitude == null || longitude == null) return;
    
    final Distance distance = const Distance();
    distanceInKm = distance.as(LengthUnit.Kilometer, userPosition, LatLng(latitude!, longitude!));
    
    if (distanceInKm! < 1) {
      double meters = distance.as(LengthUnit.Meter, userPosition, LatLng(latitude!, longitude!));
      dynamicDistance = "${meters.toStringAsFixed(0)} m";
    } else {
      dynamicDistance = "${distanceInKm!.toStringAsFixed(1)} km";
    }
  }

  static String? _sanitizeImageUrl(dynamic url) {
    if (url == null) return null;
    String str = url.toString().trim();
    if (str.isEmpty) return null;
    if (str.contains('http')) {
      return str.substring(str.indexOf('http'));
    }
    return str;
  }

  String getDisplayImage() {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      if (imageUrl!.startsWith('http')) return imageUrl!;
      if (imageUrl!.startsWith('/images/')) return "assets${imageUrl!}";
      if (imageUrl!.startsWith('assets/')) return imageUrl!;
      return "assets/images/places/$imageUrl";
    }

    // Category-specific fallbacks from Unsplash (Incredible Karnataka style)
    switch (category.toLowerCase()) {
      case 'religious':
      case 'spiritual':
        return "https://images.unsplash.com/photo-1600100397914-727633276eb1?q=80&w=800"; // Temple/Statue
      case 'heritage':
        return "https://images.unsplash.com/photo-1590050752117-23a9d7fc217c?q=80&w=800"; // Fort/Architecture
      case 'nature':
      case 'eco':
        return "https://images.unsplash.com/photo-1596404040683-9993952a514d?q=80&w=800"; // Waterfall/Greenery
      case 'adventure':
        return "https://images.unsplash.com/photo-1533130061792-64b345e4a833?q=80&w=800"; // Trekking/Hill
      default:
        return "https://images.unsplash.com/photo-1620766182966-c6eb5ed2b788?q=80&w=800"; // Hampi as generic fallback
    }
  }
}
