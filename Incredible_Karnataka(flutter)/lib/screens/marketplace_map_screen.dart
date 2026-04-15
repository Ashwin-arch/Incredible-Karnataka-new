import 'dart:convert';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/shop.dart';
import '../core/theme.dart';
import '../widgets/glass_card.dart';
import 'shop_detail_screen.dart';

class MarketplaceMapScreen extends StatefulWidget {
  const MarketplaceMapScreen({super.key});

  @override
  State<MarketplaceMapScreen> createState() => _MarketplaceMapScreenState();
}

class _MarketplaceMapScreenState extends State<MarketplaceMapScreen> {
  final MapController _mapController = MapController();
  final Set<String> _selectedCategories = {};
  List<dynamic>? _karnatakaBoundary;
  String _currentMapTheme = 'dark';
  Shop? _selectedShop;

  @override
  void initState() {
    super.initState();
    _loadBoundary();
  }

  Future<void> _loadBoundary() async {
    try {
      final String response = await rootBundle.loadString('assets/karnataka_boundary.json');
      final data = json.decode(response);
      setState(() {
        _karnatakaBoundary = data['features'];
      });
    } catch (e) {
      debugPrint("Error loading boundary: $e");
    }
  }

  String _getMapUrlTemplate() {
    switch (_currentMapTheme) {
      case 'light':
        return 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png';
      case 'satellite':
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case 'dark':
      default:
        return 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
    }
  }

  void _onToggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
      _selectedShop = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Set<String> uniqueCats = karnatakaShops.map((s) => s.category).toSet();
    final Map<String, int> categories = {
      for (var c in uniqueCats) c: karnatakaShops.where((s) => s.category == c).length
    };

    final visibleShops = _selectedCategories.isEmpty 
        ? karnatakaShops 
        : karnatakaShops.where((s) => _selectedCategories.contains(s.category)).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      drawer: _buildSidebar(categories, visibleShops.length),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: GlassCard(
              padding: const EdgeInsets.all(8),
              borderRadius: 12,
              child: Icon(LucideIcons.menu, color: Theme.of(context).colorScheme.onSurface, size: 20),
            ),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(
          "MARKETPLACE MAP".toUpperCase(),
          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: GlassCard(
              padding: const EdgeInsets.all(8),
              borderRadius: 12,
              child: const Icon(LucideIcons.x, color: Colors.white, size: 20),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(15.3173, 75.7139), // Karnataka center
              initialZoom: 6,
              minZoom: 6,
              maxZoom: 18,
              onTap: (_, __) => setState(() => _selectedShop = null),
            ),
            children: [
              TileLayer(
                urlTemplate: _getMapUrlTemplate(),
                subdomains: const ['a', 'b', 'c', 'd'],
                retinaMode: RetinaMode.isHighDensity(context),
              ),
              if (_karnatakaBoundary != null)
                PolylineLayer(
                  polylines: [
                    for (var feature in _karnatakaBoundary!)
                      if (feature['geometry']['type'] == 'Polygon')
                        Polyline(
                          points: (feature['geometry']['coordinates'][0] as List)
                              .map((coords) => LatLng(coords[1].toDouble(), coords[0].toDouble()))
                              .toList(),
                          color: const Color(0xFFF58220).withOpacity(0.6),
                          strokeWidth: 3,
                        )
                      else if (feature['geometry']['type'] == 'MultiPolygon')
                        for (var polygon in feature['geometry']['coordinates'])
                          Polyline(
                            points: (polygon[0] as List)
                                .map((coords) => LatLng(coords[1].toDouble(), coords[0].toDouble()))
                                .toList(),
                            color: const Color(0xFFF58220).withOpacity(0.6),
                            strokeWidth: 3,
                          ),
                  ],
                ),
              if (_karnatakaBoundary != null)
                PolylineLayer(
                  polylines: [
                    for (var feature in _karnatakaBoundary!)
                      if (feature['geometry']['type'] == 'Polygon')
                        Polyline(
                          points: (feature['geometry']['coordinates'][0] as List)
                              .map((coords) => LatLng(coords[1].toDouble(), coords[0].toDouble()))
                              .toList(),
                          color: const Color(0xFFFFCD00).withOpacity(0.3),
                          strokeWidth: 1,
                        )
                      else if (feature['geometry']['type'] == 'MultiPolygon')
                        for (var polygon in feature['geometry']['coordinates'])
                          Polyline(
                            points: (polygon[0] as List)
                                .map((coords) => LatLng(coords[1].toDouble(), coords[0].toDouble()))
                                .toList(),
                            color: const Color(0xFFFFCD00).withOpacity(0.3),
                            strokeWidth: 1,
                          ),
                  ],
                ),
              MarkerLayer(
                markers: visibleShops.map((shop) => Marker(
                  point: LatLng(shop.lat, shop.lng),
                  width: 44,
                  height: 44,
                  child: GestureDetector(
                    onTap: () {
                      _mapController.move(LatLng(shop.lat, shop.lng), 10);
                      setState(() => _selectedShop = shop);
                    },
                    child: _buildMarker(shop),
                  ),
                )).toList(),
              ),
            ],
          ),
          // Filter Bar
          Positioned(
            top: 120,
            left: 0,
            right: 0,
            child: _buildFilterBar(categories),
          ),
          // Selected Shop Popup
          if (_selectedShop != null)
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: _buildShopPopup(_selectedShop!),
            ),
        ],
      ),
    );
  }

  Widget _buildMarker(Shop shop) {
    bool isSelected = _selectedShop == shop;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.orange : AppColors.tertiary.withOpacity(0.9),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: isSelected ? 3 : 2),
        boxShadow: [
          if (isSelected)
            BoxShadow(
              color: AppColors.orange.withOpacity(0.5),
              blurRadius: 10,
              spreadRadius: 2,
            ),
        ],
      ),
      child: Center(
        child: Icon(
          _getIconForCategory(shop.category),
          color: Colors.white,
          size: isSelected ? 20 : 16,
        ),
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'GOVT EMPORIUMS': return LucideIcons.badgeCheck;
      case 'TOYS & CRAFTS': return LucideIcons.palette;
      case 'ART & DECOR': return LucideIcons.brush;
      case 'TEXTILES & RUGS': return LucideIcons.scissors;
      case 'REGIONAL SPECIALTIES': return LucideIcons.gem;
      default: return LucideIcons.shoppingBag;
    }
  }

  Widget _buildFilterBar(Map<String, int> categories) {
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: PopupMenuButton<String>(
          offset: const Offset(0, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          color: Theme.of(context).colorScheme.surface.withOpacity(0.95),
          onSelected: (cat) => _onToggleCategory(cat),
          itemBuilder: (context) => categories.keys.map((cat) {
            final isSelected = _selectedCategories.contains(cat);
            return PopupMenuItem<String>(
              value: cat,
              child: Row(
                children: [
                  Icon(
                    _getIconForCategory(cat),
                    size: 16,
                    color: isSelected 
                      ? (Theme.of(context).brightness == Brightness.light ? AppColors.orange : AppColors.tertiary)
                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    cat.toUpperCase(),
                    style: GoogleFonts.outfit(
                      color: isSelected 
                        ? (Theme.of(context).brightness == Brightness.light ? AppColors.orange : Colors.white)
                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w400,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                  const Spacer(),
                  if (isSelected)
                    const Icon(LucideIcons.checkCircle2, color: AppColors.tertiary, size: 14),
                ],
              ),
            );
          }).toList(),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            borderRadius: 15,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.filter, color: AppColors.tertiary, size: 18),
                const SizedBox(width: 10),
                Text(
                  _selectedCategories.isEmpty 
                    ? "SELECT CATEGORIES" 
                    : "${_selectedCategories.length} SELECTED",
                  style: GoogleFonts.outfit(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  LucideIcons.chevronDown, 
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), 
                  size: 14
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShopPopup(Shop shop) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ShopDetailScreen(shop: shop)),
        );
      },
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 20,
        hasGoldLeak: shop.category == 'GOVT EMPORIUMS',
        child: Row(
          children: [
            Hero(
              tag: 'shop_image_${shop.name}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  shop.imageUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 80, height: 80, color: Colors.grey[800],
                    child: const Icon(LucideIcons.imageOff, color: Colors.white54),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    shop.category.toUpperCase(),
                    style: TextStyle(
                      color: AppColors.orange,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    shop.name,
                    style: GoogleFonts.outfit(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(LucideIcons.mapPin, color: Theme.of(context).hintColor, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        shop.district,
                        style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.tertiary.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.arrowRight, color: AppColors.tertiary, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(Map<String, int> categories, int visibleCount) {
    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "ARTISANS &".toUpperCase(),
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 24),
                      ),
                      Text(
                        "MARKETPLACE".toUpperCase(),
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 24, color: AppColors.orange),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 2,
                        width: 40,
                        decoration: const BoxDecoration(
                          gradient: AppColors.gradRajyotsava,
                        ),
                      ),
                      const SizedBox(height: 24),
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(LucideIcons.shoppingBag, color: AppColors.tertiary),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "$visibleCount AUTHENTIC STORES",
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurface, 
                                    fontWeight: FontWeight.w900, 
                                    fontSize: 12
                                  ),
                                ),
                                Text(
                                  "certified regional crafts",
                                  style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: categories.entries.map((entry) {
                      final cat = entry.key;
                      final count = entry.value;
                      final isSelected = _selectedCategories.contains(cat);
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: GlassCard(
                          onTap: () => _onToggleCategory(cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            decoration: BoxDecoration(
                              color: isSelected 
                                ? AppColors.orange.withOpacity(0.1) 
                                : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _getIconForCategory(cat),
                                  color: isSelected ? AppColors.orange : AppColors.muted,
                                  size: 18,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    cat.toUpperCase(),
                                    style: TextStyle(
                                      color: isSelected ? AppColors.orange : Colors.white70,
                                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w500,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                Text(
                                  count.toString(),
                                  style: TextStyle(
                                    color: isSelected ? AppColors.orange : Colors.white38,
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
