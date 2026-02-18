import 'package:flutter/material.dart';

class BluetoothOffIcon extends StatelessWidget {
  const BluetoothOffIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(  
      Icons.bluetooth_disabled,
      size: 200.0,
      color: Colors.white54,
    );
  }
}