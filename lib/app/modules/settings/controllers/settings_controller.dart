import 'package:get/get.dart';

import '../../../core/theme/theme_service.dart';
import '../../../data/models/bloat_entry.dart';
import '../../../routes/app_routes.dart';
import '../../../services/device_service.dart';

class SettingsController extends GetxController {
  SettingsController(this._deviceService);

  final DeviceService _deviceService;

  bool get isDesktop => _deviceService.isDesktop;
  BackendState get backendState => _deviceService.backendState.value;
  DeviceInfo? get deviceInfo => _deviceService.deviceInfo.value;
  List<String> get availableSerials => _deviceService.availableSerials;
  String? get selectedSerial => _deviceService.selectedSerial.value;
  String get currentThemeName => ThemeService.to.currentInfo.name;
  bool get useUninstallForSystem => _deviceService.useUninstallForSystem.value;
  bool get showUnlistedSystem => _deviceService.showUnlistedSystem.value;

  void toggleUninstallMode(bool value) {
    _deviceService.useUninstallForSystem.value = value;
  }

  void toggleShowUnlistedSystem(bool value) {
    _deviceService.showUnlistedSystem.value = value;
  }

  Future<void> connectOrRefresh() async {
    if (!isDesktop && backendState != BackendState.connected) {
      await _deviceService.requestAccess();
    } else {
      await _deviceService.checkConnection();
    }
  }

  Future<void> openShizuku() => _deviceService.openShizuku();

  void selectSerial(String serial) => _deviceService.selectSerial(serial);

  void openSetupGuide() {
    Get.toNamed(AppRoutes.onboarding);
  }
}
