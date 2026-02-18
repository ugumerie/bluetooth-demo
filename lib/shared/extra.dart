import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:rpm_demo/shared/utils.dart';

final Map<DeviceIdentifier, StreamControllerReemit<bool>> _cglobal = {};
final Map<DeviceIdentifier, StreamControllerReemit<bool>> _dglobal = {};

/// connect & disconnect + update stream for a [BluetoothDevice]
extension Extra on BluetoothDevice {
  // Convienience method to get the connection stream for this device, which re-emits the latest value to new listeners.
  StreamControllerReemit<bool> get _cstream {
    _cglobal[remoteId] ??= StreamControllerReemit<bool>(initialValue: false);
    return _cglobal[remoteId]!;
  }

  // Convienience method to get the disconnection stream for this device, which re-emits the latest value to new listeners.
  StreamControllerReemit<bool> get _dstream {
    _dglobal[remoteId] ??= StreamControllerReemit<bool>(initialValue: false);
    return _dglobal[remoteId]!;
  }

  Stream<bool> get isConnecting => _cstream.stream;
  Stream<bool> get isDisconnecting => _dstream.stream;

  Future<void> connectAndUpdateStream() async {
    _cstream.add(true);
    try {
      await connect(license: License.free, mtu: null);
    } finally {
      _cstream.add(false);
    }
  }

  Future<void> disconnectAndUpdateStream({bool queue = true}) async {
    _dstream.add(true);
    try {
      await disconnect(queue: queue);
    } finally {
      _dstream.add(false);
    }
  }
}
