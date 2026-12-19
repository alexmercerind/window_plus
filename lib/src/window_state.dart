import 'dart:io';
import 'dart:ffi';
import 'package:ffi/ffi.dart';
import 'package:path/path.dart';
import 'package:win32/win32.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:safe_local_storage/safe_local_storage.dart';

import 'package:window_plus/src/common.dart';
import 'package:window_plus/src/models/saved_window_state.dart';

class WindowState {
  static const Duration _kUncloakTimeout = Duration(milliseconds: 500);

  final String application;
  final bool enableCustomFrame;
  final bool enableEventStreams;

  WindowState({
    required this.application,
    required this.enableCustomFrame,
    required this.enableEventStreams,
  }) {
    channel.setMethodCallHandler(methodCallHandler);
  }

  HWND get hwnd => HWND(Pointer.fromAddress(handle));

  Future<void> ensureInitialized() async {
    try {
      handle = await channel.invokeMethod<int>(
            kEnsureInitializedMethodName,
            {
              'enableCustomFrame': enableCustomFrame,
              'enableEventStreams': enableEventStreams,
              'savedWindowState': (await savedWindowState)?.toJson(),
            },
          ) ??
          0;
    } catch (_) {}

    WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) async {
      try {
        await channel.invokeMethod(
          kNotifyFirstFrameRasterizedMethodName,
          {
            'savedWindowState': (await savedWindowState)?.toJson(),
          },
        );
      } catch (_) {}
      if (Platform.isWindows) {
        await _uncloak();
      }
    });
  }

  Future<void> _uncloak() async {
    try {
      // The second frame is awaited because [WidgetsBinding.endOfFrame] completes before rasterization.
      await Future(() async {
        await WidgetsBinding.instance.endOfFrame;
        await WidgetsBinding.instance.endOfFrame;
      }).timeout(_kUncloakTimeout);
    } catch (_) {}
    try {
      await channel.invokeMethod(kUncloakMethodName);
    } catch (_) {}
  }

  Future<dynamic> methodCallHandler(MethodCall call) async {}

  void ensureHandleAvailable() {
    assert(handle > 0);
  }

  Future<void> save() async {
    ensureHandleAvailable();
    if (Platform.isMacOS) {
      // NO/OP
    } else if (Platform.isWindows) {
      if (!IsIconic(hwnd)) {
        final maximized = IsZoomed(hwnd);
        final windowPlacement = calloc<WINDOWPLACEMENT>();
        windowPlacement.ref.length = sizeOf<WINDOWPLACEMENT>();
        GetWindowPlacement(hwnd, windowPlacement);
        final result = SavedWindowState(
          windowPlacement.ref.rcNormalPosition.left,
          windowPlacement.ref.rcNormalPosition.top,
          windowPlacement.ref.rcNormalPosition.right - windowPlacement.ref.rcNormalPosition.left,
          windowPlacement.ref.rcNormalPosition.bottom - windowPlacement.ref.rcNormalPosition.top,
          maximized,
        );
        calloc.free(windowPlacement);
        await storage.write(result.toJson());
        debugPrint(result.toString());
      }
    } else if (Platform.isLinux) {
      final result = await channel.invokeMethod(
        kGetStateMethodName,
        {
          'savedWindowState': (await savedWindowState)?.toJson(),
        },
      );
      await storage.write(result);
      debugPrint(result.toString());
    }
  }

  Future<SavedWindowState?> get savedWindowState async {
    try {
      final data = await storage.read();
      return SavedWindowState.fromJson(data);
    } catch (_) {}
    return null;
  }

  int handle = 0;
  late final MethodChannel channel = const MethodChannel(kMethodChannelName);
  late final SafeLocalStorage storage = SafeLocalStorage(getStoragePath(application));

  static String getStoragePath(String application) {
    if (Platform.isMacOS) {
      // NO/OP
    } else if (Platform.isWindows) {
      final rfid = FOLDERID_RoamingAppData.toNative(allocator: calloc);
      PWSTR? result;
      try {
        result = SHGetKnownFolderPath(rfid, KF_FLAG_DEFAULT, null);
        return join(normalize(result.toDartString()), application, 'WindowState.JSON');
      } catch (_) {
        return join(Platform.environment['USERPROFILE']!, 'AppData', 'Roaming', application, 'WindowState.JSON');
      } finally {
        calloc.free(rfid);
        CoTaskMemFree(result);
      }
    } else if (Platform.isLinux) {
      return join(Platform.environment['HOME']!, '.config', application, 'WindowState.JSON');
    }
    throw UnimplementedError('Unsupported platform: ${Platform.operatingSystem}');
  }
}
