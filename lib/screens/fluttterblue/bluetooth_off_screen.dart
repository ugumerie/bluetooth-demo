import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:rpm_demo/shared/snackbar.dart';
import 'package:rpm_demo/widgets/flutter_blue/bluetooth_off_icon.dart';
import 'package:rpm_demo/widgets/flutter_blue/bluetooth_off_tile.dart';
import 'package:rpm_demo/widgets/flutter_blue/bluetooth_turn_on_button.dart';

class BluetoothOffScreen extends StatelessWidget {
  const BluetoothOffScreen({super.key, this.adapterState});

  final BluetoothAdapterState? adapterState;

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      key: Snackbar.snackBarKeyA,
      child: Scaffold(
        backgroundColor:  Theme.of(context).primaryColor,
        appBar: AppBar(
          backgroundColor: Theme.of(context).primaryColor,
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BluetoothOffIcon(),
              BluetoothOffTile(adapterState: adapterState),
              if (!kIsWeb && Platform.isAndroid) const BluetoothTurnOnButton(),
            ],
          ),
        ),
      ),
    );
  }
}
