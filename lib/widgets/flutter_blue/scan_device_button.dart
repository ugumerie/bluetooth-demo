import 'package:flutter/material.dart';
import 'package:rpm_demo/widgets/flutter_blue/scan_device_spinner.dart';

class ScanDeviceButton extends StatelessWidget {
  const ScanDeviceButton({
    super.key,
    required this.isScanning,
    required this.onScanPressed,
    required this.onStopPressed,
  });

  final bool isScanning;
  final VoidCallback onScanPressed;
  final VoidCallback onStopPressed;

  @override
  Widget build(BuildContext context) {
    final button = isScanning
        ? FilledButton(
            onPressed: onStopPressed,
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('STOP'),
          )
        : FilledButton(
            onPressed: onScanPressed,
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('SCAN'),
          );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [if (isScanning) const ScanDeviceSpinner(), button],
    );
  }
}
