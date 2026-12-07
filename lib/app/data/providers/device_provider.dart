import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import '../models/bloat_entry.dart';

/// Backend abstraction for running Android `pm` / `getprop` commands.
abstract class DeviceProvider {
  bool get isDesktop;

  Future<bool> isReady();

  Future<BackendState> checkState();

  Future<bool> requestAccess();

  Future<void> openShizuku();

  Future<List<String>> listAdbDevices();

  Future<Map<String, Uint8List>> fetchAppIcons(List<String> packages);

  Future<Map<String, String>> fetchAppLabels(List<String> packages);

  void selectDevice(String? serial);

  Future<ShellResult> runShell(String command);
}

/// Runs commands over USB/Wi-Fi ADB on Windows, Linux, and macOS.
class AdbDeviceProvider implements DeviceProvider {
  static const Duration _timeout = Duration(seconds: 25);

  String? _selectedSerial;
  bool? _hasIconHelper;

  @override
  bool get isDesktop => true;

  @override
  void selectDevice(String? serial) {
    _selectedSerial = serial;
    _hasIconHelper = null;
  }

  @override
  Future<List<String>> listAdbDevices() async {
    final result = await _execAdb(const ['devices']);
    if (!result.isSuccess) {
      throw DeviceException(
        result.combinedOutput.isEmpty
            ? 'Failed to query adb devices.'
            : result.combinedOutput,
      );
    }
    final lines = result.stdout.split('\n');
    final devices = <String>[];
    for (final raw in lines.skip(1)) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final parts = line.split(RegExp(r'\s+'));
      if (parts.length >= 2 && parts[1] == 'device') {
        devices.add(parts[0]);
      }
    }
    return devices;
  }

  @override
  Future<bool> isReady() async {
    try {
      final devices = await listAdbDevices();
      if (devices.isEmpty) return false;
      _selectedSerial ??= devices.first;
      return true;
    } on DeviceException {
      return false;
    }
  }

  @override
  Future<BackendState> checkState() async {
    final ok = await isReady();
    return ok ? BackendState.connected : BackendState.adbDisconnected;
  }

  @override
  Future<bool> requestAccess() => isReady();

  @override
  Future<void> openShizuku() async {}

  @override
  Future<Map<String, Uint8List>> fetchAppIcons(List<String> packages) async {
    if (packages.isEmpty) return const {};
    if (_hasIconHelper == null) {
      final check = await runShell('pm path io.github.revdfdev.bloatguard');
      _hasIconHelper = check.isSuccess && check.stdout.contains('package:');
    }
    if (_hasIconHelper != true) return const {};
    final serialArgs =
        _selectedSerial != null ? ['-s', _selectedSerial!] : const <String>[];
    final icons = <String, Uint8List>{};
    await Future.wait(
      packages.map((pkg) async {
        try {
          final result = await Process.run(
            'adb',
            [
              ...serialArgs,
              'exec-out',
              'content',
              'read',
              '--uri',
              'content://io.github.revdfdev.bloatguard.icons/$pkg',
            ],
            stdoutEncoding: null,
          ).timeout(const Duration(seconds: 8));
          if (result.exitCode == 0 && result.stdout is List<int>) {
            final bytes = Uint8List.fromList(result.stdout as List<int>);
            if (bytes.length > 8 &&
                bytes[0] == 0x89 &&
                bytes[1] == 0x50 &&
                bytes[2] == 0x4E &&
                bytes[3] == 0x47) {
              icons[pkg] = bytes;
            }
          }
        } catch (_) {}
      }),
    );
    return icons;
  }

  @override
  Future<Map<String, String>> fetchAppLabels(List<String> packages) async =>
      const {};

  @override
  Future<ShellResult> runShell(String command) async {
    final serialArgs =
        _selectedSerial != null ? ['-s', _selectedSerial!] : const <String>[];
    return _execAdb([...serialArgs, 'shell', command]);
  }

  Future<ShellResult> _execAdb(List<String> args) async {
    try {
      final result = await Process.run('adb', args).timeout(_timeout);
      return ShellResult(
        exitCode: result.exitCode,
        stdout: '${result.stdout}',
        stderr: '${result.stderr}',
      );
    } on TimeoutException {
      throw const DeviceException('ADB command timed out.');
    } on ProcessException catch (e) {
      throw DeviceException(
        'ADB not found or failed to start (${e.message}). Ensure Android Platform Tools (adb) is in PATH.',
      );
    }
  }
}

/// Runs commands on-device on Android via Shizuku MethodChannel.
class ShizukuDeviceProvider implements DeviceProvider {
  static const MethodChannel _channel =
      MethodChannel('io.github.revdfdev.bloatguard/shizuku');

  @override
  bool get isDesktop => false;

  @override
  void selectDevice(String? serial) {}

  @override
  Future<List<String>> listAdbDevices() async => const ['local-device'];

  @override
  Future<BackendState> checkState() async {
    try {
      final state = await _channel.invokeMapMethod<String, dynamic>(
        'checkShizuku',
      );
      if (state == null) return BackendState.notRunning;
      return switch (state['state'] as String?) {
        'CONNECTED' => BackendState.connected,
        'NOT_INSTALLED' => BackendState.notInstalled,
        'NOT_RUNNING' => BackendState.notRunning,
        'TOO_OLD' => BackendState.tooOld,
        'NOT_ALLOWED' => BackendState.notAllowed,
        'CONNECTING' => BackendState.connecting,
        _ => BackendState.notRunning,
      };
    } on PlatformException catch (e) {
      throw DeviceException(e.message ?? 'Shizuku check failed.');
    }
  }

  @override
  Future<bool> isReady() async => (await checkState()) == BackendState.connected;

  @override
  Future<void> openShizuku() async {
    await _channel.invokeMethod<bool>('openShizuku');
  }

  @override
  Future<Map<String, Uint8List>> fetchAppIcons(List<String> packages) async {
    if (packages.isEmpty) return const {};
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getAppIcons',
        {'packages': packages},
      );
      if (raw == null) return const {};
      return {
        for (final entry in raw.entries)
          if (entry.value is Uint8List) entry.key: entry.value as Uint8List,
      };
    } on PlatformException {
      return const {};
    }
  }

  @override
  Future<Map<String, String>> fetchAppLabels(List<String> packages) async {
    if (packages.isEmpty) return const {};
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getAppLabels',
        {'packages': packages},
      );
      if (raw == null) return const {};
      return {
        for (final entry in raw.entries)
          if (entry.value is String) entry.key: entry.value as String,
      };
    } on PlatformException {
      return const {};
    }
  }

  @override
  Future<bool> requestAccess() async {
    try {
      final granted = await _channel.invokeMethod<bool>('requestPermission');
      return granted == true;
    } on PlatformException catch (e) {
      throw DeviceException(
        e.message ?? 'Shizuku is not running or permission was denied.',
      );
    }
  }

  @override
  Future<ShellResult> runShell(String command) async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        'runShell',
        {'command': command},
      );
      if (res == null) {
        throw const DeviceException('Empty response from Shizuku.');
      }
      return ShellResult(
        exitCode: (res['exitCode'] as int?) ?? -1,
        stdout: (res['stdout'] as String?) ?? '',
        stderr: (res['stderr'] as String?) ?? '',
      );
    } on PlatformException catch (e) {
      throw DeviceException(e.message ?? 'Shizuku shell execution failed.');
    }
  }
}

/// Chooses the appropriate [DeviceProvider] for the current OS.
DeviceProvider createDeviceProvider() {
  if (Platform.isAndroid) {
    return ShizukuDeviceProvider();
  }
  return AdbDeviceProvider();
}
