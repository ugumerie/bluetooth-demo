import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothOffTile extends StatelessWidget {
  const BluetoothOffTile({super.key, this.adapterState});

  final BluetoothAdapterState? adapterState;

  @override
  Widget build(BuildContext context) {
    final state = adapterState?.toString().split('.').last;
    return Text(
      'Bluetooth Adapter is ${state ?? 'not available'}.',
      style: Theme.of(
        context,
      ).primaryTextTheme.titleSmall?.copyWith(color: Colors.white),
    );
  }
}
