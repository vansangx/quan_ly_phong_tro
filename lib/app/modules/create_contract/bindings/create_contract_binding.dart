import 'package:get/get.dart';
import '../controllers/create_contract_controller.dart';

class CreateContractBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateContractController>(
      () => CreateContractController(),
    );
  }
}
