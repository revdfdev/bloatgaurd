// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/bloat_entry.dart';
import '../../../routes/app_routes.dart';
import '../../../services/device_service.dart';
import '../../../services/prefs_service.dart';

class OnboardingController extends GetxController {
  OnboardingController(this._deviceService);

  final DeviceService _deviceService;
  final PageController pageController = PageController();

  final RxInt currentPage = 0.obs;
  final RxBool isChecking = false.obs;
  final RxnString statusError = RxnString();

  bool get isDesktop => _deviceService.isDesktop;
  BackendState get backendState => _deviceService.backendState.value;
  bool get isConnected => _deviceService.isConnected.value;

  @override
  void onInit() {
    super.onInit();
    checkConnection();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextPage() {
    if (currentPage.value < 2) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      finishOnboarding();
    }
  }

  void previousPage() {
    if (currentPage.value > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> checkConnection() async {
    isChecking.value = true;
    statusError.value = null;
    try {
      await _deviceService.checkConnection();
    } on DeviceException catch (e) {
      statusError.value = e.message;
    } finally {
      isChecking.value = false;
    }
  }

  Future<void> requestShizuku() async {
    isChecking.value = true;
    statusError.value = null;
    try {
      await _deviceService.requestAccess();
    } on DeviceException catch (e) {
      statusError.value = e.message;
    } finally {
      isChecking.value = false;
    }
  }

  Future<void> openShizuku() => _deviceService.openShizuku();

  Future<void> finishOnboarding() async {
    if (Get.isRegistered<PrefsService>()) {
      await PrefsService.to.setOnboardingCompleted(true);
    }
    await Get.offAllNamed(AppRoutes.home);
  }
}
