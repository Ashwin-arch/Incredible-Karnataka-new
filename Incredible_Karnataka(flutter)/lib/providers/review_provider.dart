import 'package:flutter/material.dart';
import '../models/review.dart';

class ReviewProvider with ChangeNotifier {
  final Map<String, List<Review>> _reviews = {};

  ReviewProvider() {
    // Add some initial mock reviews
    _addMockReviews();
  }

  List<Review> getReviewsForPlace(String placeId) {
    return _reviews[placeId] ?? [];
  }

  void addReview(String placeId, String userName, double rating, String comment) {
    final newReview = Review(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      placeId: placeId,
      userName: userName,
      rating: rating,
      comment: comment,
      timestamp: DateTime.now(),
    );

    if (!_reviews.containsKey(placeId)) {
      _reviews[placeId] = [];
    }
    _reviews[placeId]!.insert(0, newReview); // Add to top
    notifyListeners();
  }

  void updateReview(String placeId, String reviewId, String newComment, double newRating) {
    if (_reviews.containsKey(placeId)) {
      final index = _reviews[placeId]!.indexWhere((r) => r.id == reviewId);
      if (index != -1) {
        _reviews[placeId]![index] = _reviews[placeId]![index].copyWith(
          comment: newComment,
          rating: newRating,
          timestamp: DateTime.now(),
        );
        notifyListeners();
      }
    }
  }

  void deleteReview(String placeId, String reviewId) {
    if (_reviews.containsKey(placeId)) {
      _reviews[placeId]!.removeWhere((r) => r.id == reviewId);
      notifyListeners();
    }
  }

  void _addMockReviews() {
    _reviews['Narasimha Jharni Cave Temple'] = [
      Review(
        id: '1',
        placeId: 'Narasimha Jharni Cave Temple',
        userName: 'Ashwin R.',
        rating: 5.0,
        comment: 'An incredible spiritual experience. Wading through the water is unforgettable!',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Review(
        id: '2',
        placeId: 'Narasimha Jharni Cave Temple',
        userName: 'Priya K.',
        rating: 4.5,
        comment: 'Very unique temple. Make sure to carry extra clothes!',
        timestamp: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
  }
}
