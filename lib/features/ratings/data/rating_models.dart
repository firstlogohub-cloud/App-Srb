import '../../../core/data/models/booking_rating.dart';
import '../../../core/network/api_response.dart';

class RatingTag {
  const RatingTag({required this.code, required this.label});

  factory RatingTag.fromJson(JsonReader json) =>
      RatingTag(code: json.string('code'), label: json.string('label'));

  final String code;
  final String label;
}

class RatingGroup {
  const RatingGroup({required this.title, required this.tags});

  factory RatingGroup.fromJson(JsonReader json) => RatingGroup(
    title: json.text('title'),
    tags: json.readableList('tags', RatingTag.fromJson).$1,
  );

  final String title;
  final List<RatingTag> tags;
}

class RatingOptions {
  const RatingOptions({
    required this.positive,
    required this.improve,
    required this.maxComment,
  });

  factory RatingOptions.fromJson(JsonReader json) => RatingOptions(
    positive: RatingGroup.fromJson(json.object('positive')),
    improve: RatingGroup.fromJson(json.object('improve')),
    maxComment: json.integerOrNull('max_comment') ?? defaultMaxComment,
  );

  static const defaultMaxComment = 500;

  final RatingGroup positive;
  final RatingGroup improve;
  final int maxComment;

  RatingGroup groupFor(int stars) =>
      stars >= BookingRating.positiveFrom ? positive : improve;
}

class RatingRequest {
  const RatingRequest({
    required this.stars,
    this.tags = const {},
    this.comment = '',
  });

  final int stars;
  final Set<String> tags;
  final String comment;

  Map<String, dynamic> toJson() => {
    'stars': stars,
    if (tags.isNotEmpty) 'tags': tags.toList(),
    if (comment.isNotEmpty) 'comment': comment,
  };
}

class BookingRatingDto {
  const BookingRatingDto({
    required this.stars,
    required this.comment,
    required this.pointsAwarded,
  });

  factory BookingRatingDto.fromJson(JsonReader json) => BookingRatingDto(
    stars: json.integer('stars'),
    comment: json.text('comment'),
    pointsAwarded: json.integerOrNull('points_awarded') ?? 0,
  );

  static BookingRatingDto? orNull(JsonReader? json) =>
      json == null ? null : BookingRatingDto.fromJson(json);

  final int stars;
  final String comment;
  final int pointsAwarded;

  BookingRating toRating() => BookingRating(stars: stars, comment: comment);
}

class RatingReceipt {
  const RatingReceipt({
    required this.rating,
    required this.pointsAwarded,
    required this.balance,
  });

  factory RatingReceipt.fromJson(JsonReader json) {
    final rating = BookingRatingDto.fromJson(json.object('rating'));
    return RatingReceipt(
      rating: rating,
      pointsAwarded:
          json.integerOrNull('points_awarded') ?? rating.pointsAwarded,
      balance: json.integerOrNull('balance'),
    );
  }

  final BookingRatingDto rating;
  final int pointsAwarded;
  final int? balance;
}
