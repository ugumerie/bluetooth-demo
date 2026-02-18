import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:rpm_demo/shared/extra.dart';
import 'package:rpm_demo/shared/snackbar.dart';
import 'package:rpm_demo/widgets/flutter_blue/characteristic_tile.dart';
import 'package:rpm_demo/widgets/flutter_blue/descriptor_tile.dart';
import 'package:rpm_demo/widgets/flutter_blue/service_tile.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key, required this.device});

  final BluetoothDevice device;

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  int? _rssi;
  int? _mtuSize;
  BluetoothConnectionState _connectionState =
      BluetoothConnectionState.disconnected;
  List<BluetoothService> _services = [];
  bool _isDiscoveringServices = false;
  bool _isConnecting = false;
  bool _isDisconnecting = false;

  late StreamSubscription<BluetoothConnectionState>
  _connectionStateSubscription;
  late StreamSubscription<bool> _isConnectingSubscription;
  late StreamSubscription<bool> _isDisconnectingSubscription;
  late StreamSubscription<int> _mtuSubscription;

  @override
  void initState() {
    super.initState();
    _connectionStateSubscription = widget.device.connectionState.listen((
      state,
    ) {
      setState(() async {
        _connectionState = state;
        if (state == BluetoothConnectionState.connected) {
          _services = []; // must rediscover services
        }

        if (state == BluetoothConnectionState.connected && _rssi == null) {
          _rssi = await widget.device.readRssi();
        }
      });
    });

    _mtuSubscription = widget.device.mtu.listen((value) {
      setState(() {
        _mtuSize = value;
      });
    });

    _isConnectingSubscription = widget.device.isConnecting.listen((value) {
      setState(() {
        _isConnecting = value;
      });
    });

    _isDisconnectingSubscription = widget.device.isDisconnecting.listen((
      value,
    ) {
      setState(() {
        _isDisconnecting = value;
      });
    });
  }

  @override
  void dispose() {
    _connectionStateSubscription.cancel();
    _isConnectingSubscription.cancel();
    _isDisconnectingSubscription.cancel();
    _mtuSubscription.cancel();
    super.dispose();
  }

  bool get isConnected =>
      _connectionState == BluetoothConnectionState.connected;

  Future<void> onConnectPressed() async {
    try {
      await widget.device.connectAndUpdateStream();
      Snackbar.show(ABC.c, 'Connect: Success', success: true);
    } catch (e, backtrace) {
      if (e is FlutterBluePlusException &&
          e.code == FbpErrorCode.connectionCanceled.index) {
        // ignore connections canceled by the user
      } else {
        Snackbar.show(
          ABC.c,
          prettyException('Connect Error:', e),
          success: false,
        );
        debugPrint('Connect Error: $e');
        debugPrint('Connect Error Backtrace: $backtrace');
      }
    }
  }

  Future<void> onCancelPressed() async {
    try {
      await widget.device.disconnectAndUpdateStream(queue: false);
      Snackbar.show(ABC.c, 'Cancel: Success', success: true);
    } catch (e, backtrace) {
      Snackbar.show(ABC.c, prettyException('Cancel Error:', e), success: false);
      debugPrint('Cancel Error: $e');
      debugPrint('Cancel Error Backtrace: $backtrace');
    }
  }

  Future<void> onDisconnectedPressed() async {
    try {
      await widget.device.disconnectAndUpdateStream();
      Snackbar.show(ABC.c, 'Disconnect: Success', success: true);
    } catch (e, backtrace) {
      Snackbar.show(
        ABC.c,
        prettyException('Disconnect Error:', e),
        success: false,
      );
      debugPrint('Disconnect Error: $e');
      debugPrint('Disconnect Error Backtrace: $backtrace');
    }
  }

  Future<void> onDiscoverServicesPressed() async {
    setState(() {
      _isDiscoveringServices = true;
    });

    try {
      _services = await widget.device.discoverServices();
      Snackbar.show(ABC.c, 'Discover Services: Success', success: true);
    } catch (e, backtrace) {
      Snackbar.show(
        ABC.c,
        prettyException('Discover Services Error:', e),
        success: false,
      );
      debugPrint('Discover Services Error: $e');
      debugPrint('Discover Services Error Backtrace: $backtrace');
    } finally {
      setState(() {
        _isDiscoveringServices = false;
      });
    }
  }

  Future<void> onRequestMtuPressed() async {
    try {
      await widget.device.requestMtu(223, predelay: 0);
      Snackbar.show(ABC.c, 'Request MTU: Success', success: true);
    } catch (e, backtrace) {
      Snackbar.show(
        ABC.c,
        prettyException('Request MTU Error:', e),
        success: false,
      );
      debugPrint('Request MTU Error: $e');
      debugPrint('Request MTU Error Backtrace: $backtrace');
    }
  }

  List<Widget> _buildServiceTiles(BuildContext context, BluetoothDevice d) {
    return _services
        .map(
          (s) => ServiceTile(
            service: s,
            characteristicTiles: s.characteristics
                .map((c) => _buildCharacteristicTile(c))
                .toList(),
          ),
        )
        .toList();
  }

  CharacteristicTile _buildCharacteristicTile(BluetoothCharacteristic c) {
    return CharacteristicTile(
      characteristic: c,
      descriptorTiles: c.descriptors
          .map((d) => DescriptorTile(descriptor: d))
          .toList(),
    );
  }

  Widget buildSpinner(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(14.0),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: CircularProgressIndicator(
          backgroundColor: Colors.black12,
          color: Colors.black26,
        ),
      ),
    );
  }

  Widget buildRemoteId(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text('${widget.device.remoteId}'),
    );
  }

  Widget buildRssiTile(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        isConnected
            ? const Icon(Icons.bluetooth_connected)
            : const Icon(Icons.bluetooth_disabled),
        Text(
          ((isConnected && _rssi != null) ? '${_rssi!} dBm' : ''),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget buildGetServices(BuildContext context) {
    return IndexedStack(
      index: (_isDiscoveringServices) ? 1 : 0,
      children: [
        TextButton(
          onPressed: onDiscoverServicesPressed,
          child: const Text('Get Services'),
        ),
        const IconButton(
          icon: SizedBox(
            width: 18.0,
            height: 18.0,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(Colors.grey),
            ),
          ),
          onPressed: null,
        ),
      ],
    );
  }

  Widget buildMtuTile(BuildContext context) {
    return ListTile(
      title: const Text('MTU Size'),
      subtitle: Text('$_mtuSize bytes'),
      trailing: IconButton(
        icon: const Icon(Icons.edit),
        onPressed: onRequestMtuPressed,
      ),
    );
  }

  Widget buildConnectButton(BuildContext context) {
    return Row(
      children: [
        if (_isConnecting || _isDisconnecting) buildSpinner(context),
        ElevatedButton(
          onPressed: _isConnecting
              ? onCancelPressed
              : (isConnected ? onDisconnectedPressed : onConnectPressed),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
          child: Text(
            _isConnecting ? 'CANCEL' : (isConnected ? 'DISCONNECT' : 'CONNECT'),
            style: Theme.of(
              context,
            ).primaryTextTheme.labelLarge?.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      key: Snackbar.snackBarKeyC,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.device.platformName),
          actions: [buildConnectButton(context), const SizedBox(width: 15)],
        ),
        body: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              buildRemoteId(context),
              ListTile(
                leading: buildRssiTile(context),
                title: Text(
                  'Device is ${_connectionState.toString().split('.')[1]}.',
                ),
                trailing: buildGetServices(context),
              ),
              buildMtuTile(context),
              ..._buildServiceTiles(context, widget.device),
            ],
          ),
        ),
      ),
    );
  }
}
