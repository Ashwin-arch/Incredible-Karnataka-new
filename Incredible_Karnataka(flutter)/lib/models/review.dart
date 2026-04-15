class Review {
  final String id;
  final String placeId;
  final String userName;
  final String? userImageUrl;
  final double rating;
  final String comment;
  final DateTime timestamp;

  Review({
    required this.id,
    required this.placeId,
    required this.userName,
    this.userImageUrl,
    required this.rating,
    required this.comment,
    required this.timestamp,
  });

  Review copyWith({
    String? comment,
    double? rating,
    DateTime? timestamp,
  }) {
    return Review(
      id: id,
      placeId: placeId,
      userName: userName,
      userImageUrl: userImageUrl,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
