import 'package:adiunu/controller/admin/admin_reviews_controller.dart';
import 'package:adiunu/core/class/handlingdataview.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/core/theme/app_text_styles.dart';
import 'package:adiunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminReviewsScreen extends StatelessWidget {
  const AdminReviewsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminReviewsController>(
      builder: (controller) => Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.background
            : AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: Text(
            'Manage Reviews',
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
        ),
        body: 
        // HandlingDataView(
        //   statusRequest: controller.statusRequest,
        //   widget: controller.reviews.isEmpty
        //       ? EmptyState(
        //           title: 'No reviews found',
        //           message: 'No customer reviews yet',
        //           icon: Icons.star_border,
        //         )
        //       :
               ListView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.reviews.length +
                      (controller.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.reviews.length) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    final review = controller.reviews[index];
                    return _buildReviewCard(context, controller, review);
                  },
                ),
        ),
      // ),
    );
  }

  Widget _buildReviewCard(
    BuildContext context,
    AdminReviewsController controller,
    Map<String, dynamic> review,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = review['status'] ?? 'pending';
    final rating = review['rating'] ?? 5;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              review['customer_name'] ?? 'Anonymous',
                              style: AppTextStyles.h4,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              review['product_name'] ?? 'Unknown Product',
                              style: AppTextStyles.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      _buildStatusBadge(context, status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Rating
                  Row(
                    children: [
                      ...List.generate(
                        5,
                        (index) => Icon(
                          index < rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        rating.toString(),
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Review text
                  Text(
                    review['comment'] ?? '',
                    style: AppTextStyles.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Date: ${review['created_at'] ?? 'N/A'}',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 10,
                      color: isDark
                          ? AppColors.textSecondary
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 0),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (status == 'pending')
                    TextButton.icon(
                      onPressed: () =>
                          controller.approveReview(review['id'].toString()),
                      icon: const Icon(Icons.check_circle, size: 18),
                      label: const Text('Approve'),
                    ),
                  if (status == 'pending')
                    TextButton.icon(
                      onPressed: () =>
                          controller.rejectReview(review['id'].toString()),
                      icon: const Icon(Icons.cancel, size: 18),
                      label: const Text('Reject'),
                    ),
                  if (status != 'pending')
                    TextButton.icon(
                      onPressed: () {
                        Get.dialog(
                          AlertDialog(
                            title: const Text('Delete Review'),
                            content: const Text(
                              'Are you sure you want to delete this review?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: Get.back,
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  controller.deleteReview(
                                    review['id'].toString(),
                                  );
                                  Get.back();
                                },
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text('Delete'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'pending':
        color = Colors.orange;
        break;
      case 'approved':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTextStyles.bodySmall.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
