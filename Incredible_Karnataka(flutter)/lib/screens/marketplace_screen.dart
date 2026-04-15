import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/shop.dart';
import '../core/theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/auto_scrolling_category_row.dart';
import 'shop_detail_screen.dart';
import 'marketplace_map_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> with SingleTickerProviderStateMixin {
  String selectedCategory = 'all';
  late AnimationController _animController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(CurvedAnimation(parent: _animController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 900 ? 3 : (screenWidth > 600 ? 2 : 1);
    
    final filteredShops = selectedCategory == 'all'
        ? karnatakaShops
        : karnatakaShops.where((s) => s.category.toLowerCase() == selectedCategory.toLowerCase()).toList();

    return Scaffold(
      backgroundColor: Colors.transparent, // Background controlled by parent if needed, or theme
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: GlassCard(
            padding: const EdgeInsets.all(8),
            borderRadius: 12,
            child: Icon(LucideIcons.arrowLeft, color: Theme.of(context).colorScheme.onSurface, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "MARKETPLACE".toUpperCase(),
          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 20),
        ),
      ),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildCategories(),
              _buildShopGrid(filteredShops, crossAxisCount),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
          // Interactive Map Button
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: _buildInteractiveMapButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    final categories = [
      {'id': 'all', 'label': 'ALL SHOPS', 'icon': LucideIcons.shoppingBag},
      {'id': 'govt emporiums', 'label': 'GOVT EMPORIUMS', 'icon': LucideIcons.badgeCheck},
      {'id': 'toys & crafts', 'label': 'TOYS & CRAFTS', 'icon': LucideIcons.palette},
      {'id': 'art & decor', 'label': 'ART & DECOR', 'icon': LucideIcons.brush},
      {'id': 'textiles & rugs', 'label': 'TEXTILES & RUGS', 'icon': LucideIcons.scissors},
      {'id': 'regional specialties', 'label': 'REGIONAL SPECIALTIES', 'icon': LucideIcons.gem},
    ];

    return SliverToBoxAdapter(
      child: Container(
        height: 60,
        margin: const EdgeInsets.symmetric(vertical: 24),
        child: AutoScrollingCategoryRow(
          children: categories.map((cat) {
            final isSelected = selectedCategory == cat['id'];
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GlassCard(
                borderRadius: 30,
                onTap: () => setState(() => selectedCategory = cat['id'] as String),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.orange.withOpacity(0.2) : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: isSelected ? AppColors.orange.withOpacity(0.5) : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        cat['icon'] as IconData,
                        size: 16,
                        color: isSelected ? AppColors.orange : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        (cat['label'] as String).toUpperCase(),
                        style: TextStyle(
                          color: isSelected ? AppColors.orange : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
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
    );
  }

  Widget _buildShopGrid(List<Shop> shops, int crossAxisCount) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: 340, // Consistent height for grid items like Explore
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final shop = shops[index];
            return _buildShopCard(shop);
          },
          childCount: shops.length,
        ),
      ),
    );
  }

  Widget _buildShopCard(Shop shop) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ShopDetailScreen(shop: shop)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow.withOpacity(0.8),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image / Header
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: Image.network(
                      shop.imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(color: Colors.grey[800]),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GlassCard(
                      padding: const EdgeInsets.all(8),
                      borderRadius: 12,
                      child: Icon(LucideIcons.bookmark, color: Theme.of(context).colorScheme.onSurface, size: 16),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Text(
                        shop.category.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Details
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(LucideIcons.mapPin, size: 12, color: Theme.of(context).hintColor),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            shop.district,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        shop.type,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.orange, fontSize: 11, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveMapButton() {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MarketplaceMapScreen()),
          );
        },
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.orange, AppColors.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: AppColors.orange.withOpacity(0.4),
                blurRadius: 15,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.map, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Text(
                "Interact with shops".toUpperCase(),
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(LucideIcons.chevronRight, color: Colors.white, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
