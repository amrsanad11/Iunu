import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class ReviewData {
 Crud crud;
 ReviewData(this.crud);

 // Create review
 Future<dynamic> createReview(Map<String, dynamic> reviewData) async {
   var response = await crud.postData(AppLink.createReview, reviewData);
   return response.fold((l) => l, (r) => r);
 }
 
 // Update review
 Future<dynamic> updateReview(
   String reviewId,
   Map<String, dynamic> reviewData,
 ) async {
   var response = await crud.putData(
     AppLink.updateReview(reviewId),
     reviewData,
   );
   return response.fold((l) => l, (r) => r);
 }
 
 // Delete review
 Future<dynamic> deleteReview(String reviewId) async {
   var response = await crud.deleteData(AppLink.deleteReview(reviewId));
   return response.fold((l) => l, (r) => r);
 }
 
 // Get product reviews
 Future<dynamic> getProductReviews(String productId) async {
   var response = await crud.getData(AppLink.productReviews(productId));
   return response.fold((l) => l, (r) => r);
 }
 
 // Mark review helpful
 Future<dynamic> markReviewHelpful(String reviewId) async {
   var response = await crud.postData(
     AppLink.markReviewHelpful(reviewId),
     {},
   );
   return response.fold((l) => l, (r) => r);
 }
}