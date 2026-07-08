import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/review.dart';

class ReviewService {
  static const String _reviewsKey = 'product_reviews';

  Future<List<Review>> getReviewsByProductId(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final reviewsJson = prefs.getString(_reviewsKey);

    if (reviewsJson == null) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(reviewsJson);
      return decoded
          .map((e) => Review.fromJson(e as Map<String, dynamic>))
          .where((r) => r.productId == productId)
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addReview(Review review) async {
    final prefs = await SharedPreferences.getInstance();
    final reviewsJson = prefs.getString(_reviewsKey);

    final List<Map<String, dynamic>> reviews = [];
    if (reviewsJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(reviewsJson);
        reviews.addAll(decoded.map((e) => e as Map<String, dynamic>));
      } catch (e) {
        // If JSON is corrupted, start fresh
      }
    }

    reviews.add(review.toJson());
    await prefs.setString(_reviewsKey, jsonEncode(reviews));
  }

  Future<void> deleteReview(String reviewId) async {
    final prefs = await SharedPreferences.getInstance();
    final reviewsJson = prefs.getString(_reviewsKey);

    if (reviewsJson == null) {
      return;
    }

    try {
      final List<dynamic> decoded = jsonDecode(reviewsJson);
      final filtered = decoded
          .map((e) => e as Map<String, dynamic>)
          .where((r) => r['id'] != reviewId)
          .toList();
      await prefs.setString(_reviewsKey, jsonEncode(filtered));
    } catch (e) {
      // Handle error
    }
  }

  Future<double> getAverageRating(int productId) async {
    final reviews = await getReviewsByProductId(productId);
    if (reviews.isEmpty) {
      return 0.0;
    }
    final sum = reviews.fold<int>(0, (acc, r) => acc + r.rating);
    return sum / reviews.length;
  }
}
