import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:rpm_demo/shared/data_entry.dart';
import 'package:rpm_demo/shared/snackbar.dart';

class DescriptorTile extends StatefulWidget {
  const DescriptorTile({super.key, required this.descriptor});

  final BluetoothDescriptor descriptor;

  @override
  State<DescriptorTile> createState() => _DescriptorTileState();
}

class _DescriptorTileState extends State<DescriptorTile> {
  List<int> _value = [];

  late StreamSubscription<List<int>> _lastValueSubscription;

  @override
  void initState() {
    super.initState();
    _lastValueSubscription = widget.descriptor.lastValueStream.listen((value) {
      setState(() {
        _value = value;
      });
    });
  }

  @override
  void dispose() {
    _lastValueSubscription.cancel();
    super.dispose();
  }

  BluetoothDescriptor get descriptor => widget.descriptor;

  Future<void> onReadPressed() async {
    try {
      await descriptor.read();
      Snackbar.show(ABC.c, 'Descriptor Read : Success', success: true);
    } catch (e, backtrace) {
      Snackbar.show(ABC.c, prettyException('Descriptor Read Error:', e), success: false);
      debugPrint('Error reading descriptor: $e');
      debugPrintStack(stackTrace: backtrace);
    }
  }

  Future<void> onWritePressed() async {
    try {
      List<int>? data = await DataEntry.enterData(context);
      if (data != null) {
        await descriptor.write(data);
        Snackbar.show(ABC.c, 'Descriptor Write : Success', success: true);
      }
    } catch (e, backtrace) {
      Snackbar.show(ABC.c, prettyException('Descriptor Write Error:', e), success: false);
      debugPrint('Error writing descriptor: $e');
      debugPrintStack(stackTrace: backtrace);
    }
  }

  Widget buildUuid(BuildContext context) {
    String uuid = '0x${widget.descriptor.uuid.str.toUpperCase()}';
    return Text(uuid, style: const TextStyle(fontSize: 13));
  }

  Widget buildValue(BuildContext context) {
    String data = _value.toString();
    return Text(data, style: const TextStyle(fontSize: 13, color: Colors.grey));
  }

   Widget buildReadButton(BuildContext context) {
    return TextButton(
      onPressed: onReadPressed,
      child: const Text('Read'),
    );
  }

  Widget buildWriteButton(BuildContext context) {
    return TextButton(
      onPressed: onWritePressed,
      child: const Text('Write'),
    );
  }

  Widget buildButtonRow(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        buildReadButton(context),
        buildWriteButton(context),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Descriptor', style: TextStyle(color: Theme.of(context).primaryColor)),
          buildUuid(context),
          buildValue(context),
        ],
      ),
      subtitle: buildButtonRow(context),
    );
  }
}