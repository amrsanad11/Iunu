import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iunudash/controller/users/users_controller.dart';
import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:iunudash/core/class/handlingdataview.dart';
import 'package:iunudash/core/constant/routes.dart';
import 'package:iunudash/core/theme/app_colors.dart';
import 'package:iunudash/core/theme/app_text_styles.dart';
import 'package:iunudash/view/screen/users/create_user_screen.dart';
import 'package:iunudash/view/screen/users/edit_user_screen.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Users', style: AppTextStyles.bodyMedium),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Get.to(() => const CreateUserScreen());
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Get.find<UsersController>().getUsers();
            },
          ),
        ],
      ),
      body: GetBuilder<UsersController>(
        builder: (controller) => HandlingDataView(
          statusRequest: controller.statusRequest,
          widget: controller.users.isEmpty
              ? Center(
                  child: Text(
                    'No users found',
                    style: AppTextStyles.bodyLarge,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => controller.getUsers(),
                  child: ListView.builder(
                    itemCount: controller.users.length,
                    itemBuilder: (context, index) {
                      var user = controller.users[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary,
                            child: Text(
                              (user['full_name'] ?? 'U')[0].toUpperCase(),
                              style: const TextStyle(color: Color.fromARGB(255, 44, 43, 43)),
                            ),
                          ),
                          title: Text(
                            user['full_name'] ?? 'No name',
                            style: TextStyle(color: AppColors.background),
                          ),
                          subtitle: Text(
                            user['email'] ?? 'No email',
                            style: AppTextStyles.bodySmall,
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                child: const Text('Edit'),
                                onTap: () {
                                  Get.to(() => EditUserScreen(user: user));
                                },
                              ),
                              PopupMenuItem(
                                child: const Text('Delete'),
                                onTap: () =>
                                    controller.deleteUser(user['id']),
                              ),
                              PopupMenuItem(
                                child: const Text('Activate'),
                                onTap: () =>
                                    controller.activateUser(user['id']),
                              ),
                              PopupMenuItem(
                                child: const Text('Verify'),
                                onTap: () =>
                                    controller.verifyUser(user['id']),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }
}
