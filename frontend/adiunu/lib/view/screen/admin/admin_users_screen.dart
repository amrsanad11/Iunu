import 'package:adiunu/controller/admin/admin_users_controller.dart';
import 'package:adiunu/core/class/handlingdataview.dart';
import 'package:adiunu/core/theme/app_colors.dart';
import 'package:adiunu/core/theme/app_text_styles.dart';
import 'package:adiunu/view/widget/common/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminUsersController>(
      init: AdminUsersController(),   // Good practice
      builder: (controller) => Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.background
            : AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: Text(
            'Users Management',
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
        ),
        body: Column(
          children: [
            // Role Filter Chips
            Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: controller.roles.map((role) {
                    final isSelected = controller.selectedRole == role;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(role.toUpperCase()),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            controller.onRoleFilterChanged(role);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Users List with proper state handling
            Expanded(
              child: HandlingDataView(
                statusRequest: controller.statusRequest,
                widget: controller.users.isEmpty
                    ? EmptyState(
                        title: 'No users found',
                        message: 'No users in this category',
                        icon: Icons.people_outline,
                      )
                    : RefreshIndicator(
                        onRefresh: controller.refresh,
                        child: ListView.builder(
                          controller: controller.scrollController,
                          padding: const EdgeInsets.all(16),
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: controller.users.length +
                              (controller.hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == controller.users.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            final user = controller.users[index];
                            return _buildUserCard(context, controller, user);
                          },
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard(
    BuildContext context,
    AdminUsersController controller,
    Map<String, dynamic> user,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isActive = user['is_active'] ?? true;
    final isVerified = user['is_verified'] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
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
                              user['full_name'] ?? 'Unknown User',
                              style: AppTextStyles.h4,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user['email'] ?? 'N/A',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (isVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Verified',
                                style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isActive ? 'Active' : 'Inactive',
                              style: TextStyle(
                                color: isActive ? Colors.green : Colors.red,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Role: ${user['role'] ?? 'customer'}', style: AppTextStyles.bodySmall),
                  const SizedBox(height: 4),
                  Text('Phone: ${user['phone'] ?? 'N/A'}', style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: () => controller.goToUserDetails(user['id'].toString()),
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text('View'),
                  ),
                  if (!isVerified)
                    TextButton.icon(
                      onPressed: () => controller.verifyUser(user['id'].toString()),
                      icon: const Icon(Icons.verified_user, size: 18),
                      label: const Text('Verify'),
                    ),
                  if (isActive)
                    TextButton.icon(
                      onPressed: () => controller.deactivateUser(user['id'].toString()),
                      icon: const Icon(Icons.block, size: 18),
                      label: const Text('Deactivate'),
                    )
                  else
                    TextButton.icon(
                      onPressed: () => controller.activateUser(user['id'].toString()),
                      icon: const Icon(Icons.check_circle, size: 18),
                      label: const Text('Activate'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// import 'package:adiunu/controller/admin/admin_users_controller.dart';
// import 'package:adiunu/core/class/handlingdataview.dart';
// import 'package:adiunu/core/theme/app_colors.dart';
// import 'package:adiunu/core/theme/app_text_styles.dart';
// import 'package:adiunu/view/widget/common/empty_state.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class AdminUsersScreen extends StatelessWidget {
//   const AdminUsersScreen({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<AdminUsersController>(
//       builder: (controller) => Scaffold(
//         backgroundColor: Theme.of(context).brightness == Brightness.dark
//             ? AppColors.background
//             : AppColors.backgroundLight,
//         appBar: AppBar(
//           backgroundColor: AppColors.primary,
//           elevation: 0,
//           title: Text(
//             'Users Management',
//             style: AppTextStyles.h3.copyWith(color: Colors.white),
//           ),
//         ),
//         body: Column(
//           children: [
//             // Filter by role
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: Row(
//                   children: controller.roles.map((role) {
//                     final isSelected = controller.selectedRole == role;
//                     return Padding(
//                       padding: const EdgeInsets.only(right: 8),
//                       child: FilterChip(
//                         label: Text(role.toUpperCase()),
//                         selected: isSelected,
//                         onSelected: (selected) {
//                           if (selected) {
//                             controller.onRoleFilterChanged(role);
//                           }
//                         },
//                       ),
//                     );
//                   }).toList(),
//                 ),
//               ),
//             ),
//             // Users List
//             Expanded(
//               child: 
//               // HandlingDataView(
//               //   statusRequest: controller.statusRequest,
//               //   widget: controller.users.isEmpty
//               //       ? 
//               //       EmptyState(
//               //           title: 'No users found',
//               //           message: 'No users in this category',
//               //           icon: Icons.people_outline,
//               //         )
//               //       : 
//                     ListView.builder(
//                         controller: controller.scrollController,
//                         padding: const EdgeInsets.all(16),
//                         itemCount: controller.users.length +
//                             (controller.hasMore ? 1 : 0),
//                         itemBuilder: (context, index) {
//                           if (index == controller.users.length) {
//                             return const Center(
//                               child: CircularProgressIndicator(),
//                             );
//                           }
//                           final user = controller.users[index];
//                           return _buildUserCard(context, controller, user);
//                         },
//                       ),
//               // ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildUserCard(
//     BuildContext context,
//     AdminUsersController controller,
//     Map<String, dynamic> user,
//   ) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final isActive = user['is_active'] ?? true;
//     final isVerified = user['is_verified'] ?? false;

//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: Container(
//         decoration: BoxDecoration(
//           color: isDark ? AppColors.surface : AppColors.surfaceLight,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: AppColors.primary.withOpacity(0.3)),
//         ),
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               user['full_name'] ?? 'Unknown User',
//                               style: AppTextStyles.h4,
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               user['email'] ?? 'N/A',
//                               style: AppTextStyles.bodySmall,
//                             ),
//                           ],
//                         ),
//                       ),
//                       Column(
//                         children: [
//                           if (isVerified)
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 8,
//                                 vertical: 4,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: Colors.green.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: const Text(
//                                 'Verified',
//                                 style: TextStyle(
//                                   color: Colors.green,
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           const SizedBox(height: 4),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 8,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: isActive
//                                   ? Colors.green.withOpacity(0.1)
//                                   : Colors.red.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Text(
//                               isActive ? 'Active' : 'Inactive',
//                               style: TextStyle(
//                                 color: isActive ? Colors.green : Colors.red,
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Role: ${user['role'] ?? 'customer'}',
//                     style: AppTextStyles.bodySmall,
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     'Phone: ${user['phone'] ?? 'N/A'}',
//                     style: AppTextStyles.bodySmall,
//                   ),
//                 ],
//               ),
//             ),
//             Divider(height: 0),
//             Padding(
//               padding: const EdgeInsets.all(8),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   TextButton.icon(
//                     onPressed: () =>
//                         controller.goToUserDetails(user['id'].toString()),
//                     icon: const Icon(Icons.visibility, size: 18),
//                     label: const Text('View'),
//                   ),
//                   if (!isVerified)
//                     TextButton.icon(
//                       onPressed: () =>
//                           controller.verifyUser(user['id'].toString()),
//                       icon: const Icon(Icons.verified_user, size: 18),
//                       label: const Text('Verify'),
//                     ),
//                   if (isActive)
//                     TextButton.icon(
//                       onPressed: () =>
//                           controller.deactivateUser(user['id'].toString()),
//                       icon: const Icon(Icons.block, size: 18),
//                       label: const Text('Deactivate'),
//                     ),
//                   if (!isActive)
//                     TextButton.icon(
//                       onPressed: () =>
//                           controller.activateUser(user['id'].toString()),
//                       icon: const Icon(Icons.check_circle, size: 18),
//                       label: const Text('Activate'),
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
