// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/shield_graphic.dart';
import '../../../data/models/bloat_entry.dart';
import '../../../routes/app_routes.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('app_title'.tr),
        actions: [
          IconButton(
            tooltip: 'Theme Studio',
            onPressed: () => Get.toNamed(AppRoutes.themes),
            icon: const Icon(Icons.palette_outlined),
          ),
          TextButton(
            onPressed: controller.finishOnboarding,
            child: Text('onb_skip'.tr),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: controller.pageController,
              onPageChanged: controller.onPageChanged,
              children: [
                _WelcomeStep(theme: theme),
                _SetupStep(controller: controller),
                _FlagsLegendStep(theme: theme),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Obx(() {
              final page = controller.currentPage.value;
              return Row(
                children: [
                  if (page > 0)
                    OutlinedButton.icon(
                      onPressed: controller.previousPage,
                      icon: const Icon(Icons.arrow_back),
                      label: Text('onb_back'.tr),
                    )
                  else
                    const SizedBox(width: 96),
                  const Spacer(),
                  Row(
                    children: List.generate(
                      3,
                      (index) => Container(
                        width: page == index ? 20 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: page == index
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: controller.nextPage,
                    icon: Icon(
                      page == 2 ? Icons.rocket_launch : Icons.arrow_forward,
                    ),
                    label: Text(page == 2 ? 'onb_start'.tr : 'onb_next'.tr),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const ShieldPhoneGraphic(size: 124, isConnected: true),
              const SizedBox(height: 20),
              Text(
                'onb_step1_title'.tr,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'onb_step1_body'.tr,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetupStep extends StatelessWidget {
  const _SetupStep({required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Obx(() {
            final state = controller.backendState;
            final connected = state == BackendState.connected;

            return Column(
              children: [
                ShieldPhoneGraphic(size: 96, isConnected: connected),
                const SizedBox(height: 14),
                Text(
                  controller.isDesktop
                      ? 'onb_step2_title_desktop'.tr
                      : 'onb_step2_title_android'.tr,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                _StatusBanner(
                  state: state,
                  isChecking: controller.isChecking.value,
                  error: controller.statusError.value,
                ),
                const SizedBox(height: 16),
                if (controller.isDesktop) ...const [
                  _StepTile(
                    number: '1',
                    icon: Icons.developer_mode,
                    title: 'Enable Developer Options',
                    subtitle: 'Settings -> About phone -> tap Build number 7 times.',
                  ),
                  _StepTile(
                    number: '2',
                    icon: Icons.usb,
                    title: 'Enable USB Debugging',
                    subtitle: 'Turn on USB debugging and accept the prompt.',
                  ),
                  _StepTile(
                    number: '3',
                    icon: Icons.terminal,
                    title: 'Install ADB',
                    subtitle: 'Ensure Android Platform Tools (adb) is in PATH.',
                  ),
                ] else ...const [
                  _StepTile(
                    number: '1',
                    icon: Icons.download_for_offline_outlined,
                    title: 'Install Shizuku',
                    subtitle: 'Install Shizuku or a compatible fork.',
                  ),
                  _StepTile(
                    number: '2',
                    icon: Icons.wifi_tethering,
                    title: 'Start via Wireless Debugging',
                    subtitle: 'Pair Wireless debugging and tap Start in Shizuku.',
                  ),
                  _StepTile(
                    number: '3',
                    icon: Icons.check_circle_outline,
                    title: 'Allow BloatGuard',
                    subtitle: 'Tap Allow in Shizuku below.',
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    if (!controller.isDesktop) ...[
                      OutlinedButton.icon(
                        onPressed: controller.openShizuku,
                        icon: const Icon(Icons.open_in_new),
                        label: Text('open_shizuku'.tr),
                      ),
                      FilledButton.icon(
                        onPressed: controller.requestShizuku,
                        icon: const Icon(Icons.security),
                        label: Text('grant_shizuku'.tr),
                      ),
                    ],
                    FilledButton.tonalIcon(
                      onPressed: controller.checkConnection,
                      icon: const Icon(Icons.refresh),
                      label: Text('retry'.tr),
                    ),
                  ],
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _FlagsLegendStep extends StatelessWidget {
  const _FlagsLegendStep({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final colors = theme.extension<SafetyColors>() ?? SafetyColors.light;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              Icon(Icons.flag_rounded, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                'onb_step3_title'.tr,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              _LegendCard(
                icon: Icons.check_circle,
                color: colors.recommended,
                title: 'safety_recommended'.tr,
                subtitle: 'Telemetry, ad services, and preinstalled stubs.',
              ),
              _LegendCard(
                icon: Icons.verified_outlined,
                color: colors.safe,
                title: 'safety_safe'.tr,
                subtitle: 'Stock or Google apps with FOSS alternatives.',
              ),
              _LegendCard(
                icon: Icons.warning_amber_rounded,
                color: colors.caution,
                title: 'safety_caution'.tr,
                subtitle: 'Defaults (Dialer, SMS, Keyboard). Set a replacement first.',
              ),
              _LegendCard(
                icon: Icons.dangerous_outlined,
                color: colors.unsafe,
                title: 'safety_unsafe'.tr,
                subtitle: 'Core OS packages. Protected from removal.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.state,
    required this.isChecking,
    this.error,
  });

  final BackendState state;
  final bool isChecking;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, color, text) = switch (state) {
      BackendState.connected => (
          Icons.check_circle,
          const Color(0xFF16A34A),
          'Connected and ready to scan packages.',
        ),
      BackendState.notInstalled => (
          Icons.download,
          theme.colorScheme.error,
          'Shizuku is not installed on this phone.',
        ),
      BackendState.notRunning => (
          Icons.play_circle_outline,
          const Color(0xFFB45309),
          'Shizuku is installed, but not running yet.',
        ),
      BackendState.tooOld => (
          Icons.update,
          theme.colorScheme.error,
          'Shizuku version is too old. Please update Shizuku.',
        ),
      BackendState.notAllowed => (
          Icons.lock_open,
          const Color(0xFFB45309),
          'Shizuku is running. Tap "Allow BloatGuard in Shizuku".',
        ),
      BackendState.connecting => (
          Icons.sync,
          theme.colorScheme.primary,
          'Connecting to Shizuku service...',
        ),
      BackendState.adbDisconnected => (
          Icons.usb_off,
          const Color(0xFFB45309),
          'No authorized ADB device detected.',
        ),
    };

    return Card(
      color: color.withValues(alpha: 0.12),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            isChecking
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                error ?? text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.number,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 16,
        child: Text(number, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      title: Row(
        children: [
          Icon(icon, size: 17, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      subtitle: Text(subtitle),
    );
  }
}

class _LegendCard extends StatelessWidget {
  const _LegendCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color, size: 26),
      title: Text(
        title,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(subtitle),
    );
  }
}
