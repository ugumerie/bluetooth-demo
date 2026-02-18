import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:rpm_demo/shared/snackbar.dart';

class BluetoothTurnOnButton extends StatelessWidget {
  const BluetoothTurnOnButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: ElevatedButton(
        onPressed: () async {
          try {
            if (!kIsWeb && Platform.isAndroid) {
              await FlutterBluePlus.turnOn();
            }
          } catch (e, backtrace) {
            Snackbar.show(ABC.a, prettyException('Error Turning On Bluetooth', e), success: false);
            debugPrint('Error Turning On Bluetooth: $e');
            debugPrintStack(stackTrace: backtrace);
          }
        },
        child: const Text('TURN ON'),
      ),
    );
  }
}
