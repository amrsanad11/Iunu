// import 'package:adiunu/apilinks.dart';
// import 'package:adiunu/core/class/crud.dart';

// class NotificationsData {
//   Crud crud;
//   NotificationsData(this.crud);

//   Future<dynamic> getNotifications() async {
//     var response = await crud.getData(AppLink.notifications);
//     return response.fold((l) => l, (r) => r);
//   }

//   Future<dynamic> markAsRead(String notificationId) async {
//     var response = await crud.postData(
//       AppLink.markNotificationRead(notificationId),
//       {},
//     );
//     return response.fold((l) => l, (r) => r);
//   }

//   Future<dynamic> markAllAsRead() async {
//     var response = await crud.postData(AppLink.markAllNotificationsRead, {});
//     return response.fold((l) => l, (r) => r);
//   }

//   Future<dynamic> deleteNotification(String notificationId) async {
//     var response = await crud.deleteData(AppLink.deleteNotification(notificationId));
//     return response.fold((l) => l, (r) => r);
//   }
// }
