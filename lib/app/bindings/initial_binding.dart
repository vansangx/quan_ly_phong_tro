import 'package:get/get.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Inject các repository và provider dùng chung toàn app ở đây
    // Get.put(ApiProvider(), permanent: true);
  }
}
