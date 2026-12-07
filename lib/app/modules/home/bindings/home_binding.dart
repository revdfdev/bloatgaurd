import 'package:get/get.dart';

import '../../../data/repositories/bloat_repository.dart';
import '../../../services/device_service.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    final deviceService = Get.find<DeviceService>();
    Get.lazyPut<BloatRepository>(
      () => BloatRepository(deviceService.provider),
    );
    Get.lazyPut<HomeController>(
      () => HomeController(deviceService, Get.find<BloatRepository>()),
    );
  }
}
