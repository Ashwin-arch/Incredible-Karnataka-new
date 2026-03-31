import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../models/place.dart';
import '../models/review.dart';
import '../providers/review_provider.dart';

class ReviewsScreen extends StatefulWidget {
  final Place place;

  const ReviewsScreen({super.key, required this.place});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final TextEditingController _commentController = TextEditingController();
  double _currentRating = 5.0;

  void _showAddReviewSheet({Review? existingReview}) {
    if (existingReview != null) {
      _commentController.text = existingReview.comment;
      _currentRating = existingReview.rating;
    } else {
      _commentController.clear();
      _currentRating = 5.0;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF0F1218),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                existingReview != null ? "EDIT REVIEW" : "WRITE A REVIEW",
                style: GoogleFonts.dmMono(color: const Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) => IconButton(
                  onPressed: () => setModalState(() => _currentRating = index + 1.0),
                  icon: Icon(
                    index < _currentRating ? LucideIcons.star : LucideIcons.star,
                    color: index < _currentRating ? const Color(0xFFFFD700) : Colors.white12,
                    fill: index < _currentRating ? 1.0 : 0.0,
                  ),
                )),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _commentController,
                maxLines: 4,
                style: GoogleFonts.inter(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Share your experience...",
                  hintStyle: GoogleFonts.inter(color: Colors.white24),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF00E5FF), width: 1)),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (_commentController.text.isNotEmpty) {
                      final provider = Provider.of<ReviewProvider>(context, listen: false);
                      if (existingReview != null) {
                        provider.updateReview(widget.place.name, existingReview.id, _commentController.text, _currentRating);
                      } else {
                        provider.addReview(widget.place.name, "You", _currentRating, _commentController.text);
                      }
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    existingReview != null ? "UPDATE" : "POST REVIEW",
                    style: GoogleFonts.dmMono(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090B10),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: const Color(0xFF0F1218),
            expandedHeight: 120,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                "Reviews: ${widget.place.name}",
                style: GoogleFonts.playfairDisplay(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              background: Container(color: const Color(0xFF0F1218)),
            ),
          ),
          Consumer<ReviewProvider>(
            builder: (context, provider, child) {
              final reviews = provider.getReviewsForPlace(widget.place.name);
              if (reviews.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.messageSquare, color: Colors.white10, size: 64),
                        const SizedBox(height: 16),
                        Text(
                          "No reviews yet.",
                          style: GoogleFonts.inter(color: Colors.white24),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildReviewCard(reviews[index]),
                    childCount: reviews.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddReviewSheet(),
        backgroundColor: const Color(0xFF00E5FF),
        icon: const Icon(LucideIcons.plus, color: Colors.black),
        label: Text("WRITE REVIEW", style: GoogleFonts.dmMono(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildReviewCard(Review review) {
    final isMe = review.userName == "You";
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1218),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF1E2535),
                child: Text(review.userName[0], style: const TextStyle(color: Color(0xFF00E5FF))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: List.generate(5, (index) => Icon(
                        LucideIcons.star,
                        size: 10,
                        color: index < review.rating ? const Color(0xFFFFD700) : Colors.white12,
                      )),
                    ),
                  ],
                ),
              ),
              if (isMe) ...[
                IconButton(
                  icon: const Icon(LucideIcons.edit2, size: 16, color: Colors.white38),
                  onPressed: () => _showAddReviewSheet(existingReview: review),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.trash2, size: 16, color: Color(0xFFFF4D6D)),
                  onPressed: () => Provider.of<ReviewProvider>(context, listen: false).deleteReview(widget.place.name, review.id),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Text(
            review.comment,
            style: GoogleFonts.inter(color: const Color(0xFF8A95A8), height: 1.5),
          ),
          const SizedBox(height: 12),
          Text(
            "${review.timestamp.day}/${review.timestamp.month}/${review.timestamp.year}",
            style: GoogleFonts.dmMono(color: Colors.white10, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
