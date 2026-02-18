import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:rpm_demo/screens/fluttterblue/device_screen.dart';
import 'package:rpm_demo/shared/extra.dart';
import 'package:rpm_demo/shared/snackbar.dart';
import 'package:rpm_demo/widgets/flutter_blue/scan_device_button.dart';
import 'package:rpm_demo/widgets/flutter_blue/scan_result_tile.dart';
import 'package:rpm_demo/widgets/flutter_blue/system_device_tile.dart';

class ScanDeviceScreen extends StatefulWidget {
  const ScanDeviceScreen({super.key});

  @override
  State<ScanDeviceScreen> createState() => _ScanDeviceScreenState();
}

class _ScanDeviceScreenState extends State<ScanDeviceScreen> {
  List<BluetoothDevice> _systemDevices = [];
  List<ScanResult> _scanResults = [];
  bool _isScanning = false;
  late StreamSubscription<List<ScanResult>> _scanResultsSubscription;
  late StreamSubscription<bool> _isScanningSubscription;

  @override
  void initState() {
    super.initState();
    _scanResultsSubscription = FlutterBluePlus.scanResults.listen(
      (results) {
        setState(() {
          _scanResults = results;
        });
      },
      onError: (e) {
        Snackbar.show(ABC.b, prettyException('Scan Error:', e), success: false);
      },
    );

    _isScanningSubscription = FlutterBluePlus.isScanning.listen((isScanning) {
      setState(() {
        _isScanning = isScanning;
      });
    });
  }

  @override
  void dispose() {
    _scanResultsSubscription.cancel();
    _isScanningSubscription.cancel();
    super.dispose();
  }

  Future<void> onScanPressed() async {
    try {
      // `withServices` is required on iOS for privacy purposes, ignored on android.
      var withServices = [Guid('180f')]; // Battery Service
      _systemDevices = await FlutterBluePlus.systemDevices(withServices);
    } catch (e, backtrace) {
      Snackbar.show(
        ABC.b,
        prettyException('System Devices Error:', e),
        success: false,
      );
      debugPrint('System Devices Error: $e');
      debugPrint('System Devices Error Backtrace: $backtrace');
    }

    try {
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 30),
        webOptionalServices: [
          Guid('180f'), // battery
          Guid('180a'), // device info
          Guid('1800'), // generic access
          Guid('6e400001-b5a3-f393-e0a9-e50e24dcca9e'), // Nordic UART
        ], // Battery Service
      );
    } catch (e, backtrace) {
      Snackbar.show(
        ABC.b,
        prettyException('Start Scan Error:', e),
        success: false,
      );
      debugPrint('Start Scan Error: $e');
      debugPrint('Start Scan Error Backtrace: $backtrace');
    }
  }

  Future<void> onStopPressed() async {
    try {
      await FlutterBluePlus.stopScan();
    } catch (e, backtrace) {
      Snackbar.show(
        ABC.b,
        prettyException('Stop Scan Error:', e),
        success: false,
      );
      debugPrint('Stop Scan Error: $e');
      debugPrint('Stop Scan Error Backtrace: $backtrace');
    }
  }

  void onConnectPressed(BluetoothDevice device) {
    device.connectAndUpdateStream().catchError((e, backtrace) {
      Snackbar.show(
        ABC.c,
        prettyException('Connect Error:', e),
        success: false,
      );
      debugPrint('Connect Error: $e');
      debugPrint('Connect Error Backtrace: $backtrace');
    });

    MaterialPageRoute route = MaterialPageRoute(
      builder: (context) => DeviceScreen(device: device),
      settings: const RouteSettings(name: '/DeviceScreen'),
    );
    Navigator.push(context, route);
  }

  Future<void> onRefresh() async {
    if (!_isScanning) {
      FlutterBluePlus.startScan(timeout: const Duration(seconds: 30));
    }

    return Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      key: Snackbar.snackBarKeyB,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Find Devices'),
          actions: [
            ScanDeviceButton(
              isScanning: _isScanning,
              onScanPressed: onScanPressed,
              onStopPressed: onStopPressed,
            ),
            const SizedBox(width: 15),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView(
            children: [
              ..._systemDevices.map(
                (d) => SystemDeviceTile(
                  device: d,
                  onOpen: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => DeviceScreen(device: d),
                      settings: const RouteSettings(name: '/DeviceScreen'),
                    ),
                  ),
                  onConnect: () => onConnectPressed(d),
                ),
              ),
              ..._scanResults.map(
                (r) => ScanResultTile(
                  result: r,
                  onTap: () => onConnectPressed(r.device),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
