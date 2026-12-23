class BookingRating {
  const BookingRating({required this.stars, this.comment = ''});

  static const maxStars = 5;
  static const positiveFrom = 4;

  final int stars;
  final String comment;
}
