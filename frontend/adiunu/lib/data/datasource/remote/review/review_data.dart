import 'package:adiunu/apilinks.dart';
import 'package:adiunu/core/class/crud.dart';

class ReviewData {
  Crud crud;
  ReviewData(this.crud);

  // list of reviews with pagination
  Future<dynamic> getReviews({int page = 1, int limit = 10}) async {
    var response = await crud.getData("${AppLink.reviewsList}?page=$page&limit=$limit");
    return response.fold((l) => l, (r) => r);
  }

  // details review
  Future<dynamic> getReviewDetails(String reviewId) async {
    var response = await crud.getData(AppLink.reviewDetails(reviewId));
    return response.fold((l) => l, (r) => r);
  }

  // stats review
  Future<dynamic> getReviewStats() async {
    var response = await crud.getData(AppLink.reviewStats);
    return response.fold((l) => l, (r) => r);
  }
  // approve review
    Future<dynamic> approveReview(String reviewId) async {
      var response = await crud.postData(AppLink.reviewApprove(reviewId), {});
      return response.fold((l) => l, (r) => r);
    }
  // reject review
  Future<dynamic> rejectReview(String reviewId) async {
    var response = await crud.postData(AppLink.reviewReject(reviewId), {});
    return response.fold((l) => l, (r) => r);
  }
  // delete review
  Future<dynamic> deleteReview(String reviewId) async {
    var response = await crud.deleteData(AppLink.reviewDelete(reviewId));
    return response.fold((l) => l, (r) => r);
  }
}
