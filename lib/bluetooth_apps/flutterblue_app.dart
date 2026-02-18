import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:rpm_demo/screens/fluttterblue/bluetooth_off_screen.dart';
import 'package:rpm_demo/screens/fluttterblue/scan_device_screen.dart';

class FlutterblueApp extends StatefulWidget {
  const FlutterblueApp({super.key});

  @override
  State<FlutterblueApp> createState() => _FlutterblueAppState();
}

class _FlutterblueAppState extends State<FlutterblueApp> {
  BluetoothAdapterState _adapterState = BluetoothAdapterState.unknown;
  late StreamSubscription<BluetoothAdapterState> _adapterStateSubscription;

  @override
  void initState() {
    super.initState();
    _adapterStateSubscription = FlutterBluePlus.adapterState.listen((state) {
      setState(() => _adapterState = state);
    });
  }

  @override
  void dispose() {
    _adapterStateSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = switch (_adapterState) {
      BluetoothAdapterState.on => const ScanDeviceScreen(),
      _ => BluetoothOffScreen(adapterState: _adapterState),
    };

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FlutterBluePlus Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
      ),
      home: screen,
      navigatorObservers: [BluetoothAdapterStateObserver()],
    );
  }
}


// This observer listens for bluetooth off and dismisses the DeviceScreen
class BluetoothAdapterStateObserver extends NavigatorObserver {
  StreamSubscription<BluetoothAdapterState>? _adapterStateSubscription;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route.settings.name == '/DeviceScreen') {
      // Start listening to bluetooth state changes when a new route is pushed
      _adapterStateSubscription ??= FlutterBluePlus.adapterState.listen((state) {
        if (state != BluetoothAdapterState.on) {
          // Pop the current route if Bluetooth is off
          navigator?.pop();
        }
      });
    } 
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (route.settings.name == '/DeviceScreen') {
      // Stop listening to bluetooth state changes when the route is popped
      _adapterStateSubscription?.cancel();
      _adapterStateSubscription = null;
    }
  }
}
