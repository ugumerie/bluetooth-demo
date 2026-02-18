import 'package:flutter/material.dart';

class ScanDeviceSpinner extends StatelessWidget {
  const ScanDeviceSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(right: 20.0),
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
    );
  }
}
