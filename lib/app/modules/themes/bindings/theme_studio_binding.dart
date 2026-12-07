import 'package:get/get.dart';

import '../controllers/theme_studio_controller.dart';

class ThemeStudioBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ThemeStudioController>(ThemeStudioController.new);
  }
}
