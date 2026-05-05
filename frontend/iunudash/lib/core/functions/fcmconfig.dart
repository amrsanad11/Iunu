import 'package:firebase_messaging/firebase_messaging.dart';

fcmconfig() async {
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('🚀 Foreground message received:');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
  });

//   FirebaseMessaging.onMessageOpenedApp.listen((message) {
//     print("📲 Notification clicked while app in background.");
//   });

//   FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
// }

// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   FirebaseMessaging.instance.getInitialMessage().then((message) {
//     if (message != null) {
//       print("📱 App opened from terminated state via notification.");
//     }
//   });
}