import 'package:get/get.dart';

import '../data/models/bloat_entry.dart';
import '../data/providers/device_provider.dart';
import 'prefs_service.dart';

/// App-wide GetX service managing the active ADB/Shizuku backend.
class DeviceService extends GetxService {
  DeviceService({DeviceProvider? provider})
      : _provider = provider ?? createDeviceProvider();

  final DeviceProvider _provider;

  DeviceProvider get provider => _provider;
  bool get isDesktop => _provider.isDesktop;

  final RxBool isConnected = false.obs;
  final Rx<BackendState> backendState = BackendState.adbDisconnected.obs;
  final Rxn<DeviceInfo> deviceInfo = Rxn<DeviceInfo>();
  final RxList<String> availableSerials = <String>[].obs;
  final RxnString selectedSerial = RxnString();
  final RxBool useUninstallForSystem = false.obs;
  final RxBool showUnlistedSystem = false.obs;

  Worker? _uninstallWorker;
  Worker? _unlistedWorker;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<PrefsService>()) {
      useUninstallForSystem.value = PrefsService.to.useUninstallForSystem;
      showUnlistedSystem.value = PrefsService.to.showUnlistedSystem;
      _uninstallWorker = ever<bool>(useUninstallForSystem, (val) {
        PrefsService.to.setUseUninstallForSystem(val);
      });
      _unlistedWorker = ever<bool>(showUnlistedSystem, (val) {
        PrefsService.to.setShowUnlistedSystem(val);
      });
    }
  }

  @override
  void onClose() {
    _uninstallWorker?.dispose();
    _unlistedWorker?.dispose();
    super.onClose();
  }

  Future<bool> checkConnection() async {
    if (_provider.isDesktop) {
      final serials = await _provider.listAdbDevices();
      availableSerials.assignAll(serials);
      if (serials.isEmpty) {
        isConnected.value = false;
        backendState.value = BackendState.adbDisconnected;
        deviceInfo.value = null;
        return false;
      }
      if (selectedSerial.value == null ||
          !serials.contains(selectedSerial.value)) {
        selectedSerial.value = serials.first;
      }
      _provider.selectDevice(selectedSerial.value);
      isConnected.value = true;
      backendState.value = BackendState.connected;
      return true;
    }

    final state = await _provider.checkState();
    backendState.value = state;
    final ready = state == BackendState.connected;
    isConnected.value = ready;
    return ready;
  }

  Future<bool> requestAccess() async {
    final granted = await _provider.requestAccess();
    await checkConnection();
    return granted;
  }

  Future<void> openShizuku() => _provider.openShizuku();

  void selectSerial(String serial) {
    selectedSerial.value = serial;
    _provider.selectDevice(serial);
  }
}
