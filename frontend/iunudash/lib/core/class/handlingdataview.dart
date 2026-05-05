import 'package:iunudash/core/class/StatusRequest.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class HandlingDataView extends StatelessWidget {
  const HandlingDataView({
    super.key,
    required this.statusRequest,
    required this.widget,
  });

  final Widget widget;
  final StatusRequest statusRequest;

  @override
  Widget build(BuildContext context) {
    switch (statusRequest) {
      case StatusRequest.loading:
        return Center(
          child: Lottie.asset("assets/loading.json", width: 120, height: 120),
        );

      case StatusRequest.success:
        return widget;

      case StatusRequest.failure:
        return _buildMessage(
          icon: Icons.error_outline,
          title: "Something went wrong",
          subtitle: "Please try again later.",
        );

      case StatusRequest.serverfailure:
        return _buildMessage(
          icon: Icons.dns_outlined,
          title: "Server error",
          subtitle: "We're having trouble on our side. Try again shortly.",
        );

      case StatusRequest.offlinefailure:
        return _buildMessage(
          icon: Icons.wifi_off,
          title: "No internet connection",
          subtitle: "Check your connection and try again.",
        );

      case StatusRequest.empty:
        return _buildMessage(
          icon: Icons.inbox_outlined,
          title: "No data found",
          subtitle: "Looks like there's nothing here yet.",
        );

      default:
        return widget;
    }
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
// import 'package:iunu/core/class/StatusRequest.dart';
// import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';

// class HandlingDataView extends StatelessWidget {
//   const HandlingDataView({
//     super.key,
//     required this.statusRequest,
//     required this.widget,
//   });

//   final Widget widget;
//   final StatusRequest statusRequest;

//   @override
//   Widget build(BuildContext context) {
//     return statusRequest == StatusRequest.loading
//         ? Center(
//             child: Lottie.asset("assets/loading.json", width: 100, height: 100),
//           )
//         : statusRequest == StatusRequest.success
//         ? widget
//         : statusRequest == StatusRequest.failure
//         ? Center(child: Text("Failure"))
//         : statusRequest == StatusRequest.serverfailure
//         ? Center(child: Text("Server Failure"))
//         : statusRequest == StatusRequest.offlinefailure
//         ? Center(child: Text("Offline Failure"))
//         : widget;
//   }
// }
