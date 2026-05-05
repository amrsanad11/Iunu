import 'package:iunudash/routes/apilinks.dart';
import 'package:iunudash/core/class/crud.dart';

class Reviews {
  Crud crud;
  Reviews(this.crud);

  Future<dynamic> getReviews() async {
    var response = await crud.getData(ApiLinks.reviews);
    return response.fold(
      (l) => throw Exception('Failed to load reviews: $l'),
      (r) => r,
    );
  }

  Future<dynamic> approveReview(String id) async {
    var response = await crud.postData(ApiLinks.approveReview(id), {});
    return response.fold(
      (l) => throw Exception('Failed to approve review: $l'),
      (r) => r,
    );
  }

  Future<dynamic> deleteReview(String id) async {
    var response = await crud.deleteData(ApiLinks.deleteReview(id));
    return response.fold(
      (l) => throw Exception('Failed to delete review: $l'),
      (r) => r,
    );
  }

  // reject review
  Future<dynamic> rejectReview(String id) async {
    var response = await crud.postData(ApiLinks.rejectReview(id), {});
    return response.fold(
      (l) => throw Exception('Failed to reject review: $l'),
      (r) => r,
    );
  }
}