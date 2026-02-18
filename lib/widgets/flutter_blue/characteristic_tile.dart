import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:rpm_demo/shared/data_entry.dart';
import 'package:rpm_demo/shared/snackbar.dart';
import 'package:rpm_demo/widgets/flutter_blue/descriptor_tile.dart';

class CharacteristicTile extends StatefulWidget {
  const CharacteristicTile({
    super.key,
    required this.characteristic,
    required this.descriptorTiles,
  });

  final BluetoothCharacteristic characteristic;
  final List<DescriptorTile> descriptorTiles;

  @override
  State<CharacteristicTile> createState() => _CharacteristicTileState();
}

class _CharacteristicTileState extends State<CharacteristicTile> {
  List<int> _value = [];

  late StreamSubscription<List<int>> _lastValueSubscription;

  @override
  void initState() {
    super.initState();
    _lastValueSubscription = widget.characteristic.lastValueStream.listen((
      value,
    ) {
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

  BluetoothCharacteristic get characteristic => widget.characteristic;

  Future<void> onReadPressed() async {
    try {
      await characteristic.read();
      Snackbar.show(ABC.c, 'Read: Success', success: true);
    } catch (e, backtrace) {
      Snackbar.show(ABC.c, prettyException('Read Error:', e), success: false);
      debugPrint('Read Error: $e');
      debugPrint('Error reading characteristic: $backtrace');
    }
  }

  Future<void> onWritePressed() async {
    try {
      List<int>? value = await DataEntry.enterData(context);
      if (value != null) {
        await characteristic.write(
          value,
          withoutResponse: characteristic.properties.writeWithoutResponse,
        );
        Snackbar.show(ABC.c, 'Write: Success', success: true);
        if (characteristic.properties.read) {
          await characteristic.read();
        }
      }
    } catch (e, backtrace) {
      Snackbar.show(ABC.c, prettyException('Write Error:', e), success: false);
      debugPrint('Write Error: $e');
      debugPrint('Error writing characteristic: $backtrace');
    }
  }

  Future<void> onSubscribePressed() async {
    try {
      String op = characteristic.isNotifying ? 'Unsubscribe' : 'Subscribe';
      await characteristic.setNotifyValue(!characteristic.isNotifying);
      Snackbar.show(ABC.c, '$op: Success', success: true);
      if (characteristic.properties.read) {
        await characteristic.read();
        setState(() {});
      }
    } catch (e, backtrace) {
      Snackbar.show(
        ABC.c,
        prettyException('Subscribe Error:', e),
        success: false,
      );
      debugPrint('Subscribe Error: $e');
      debugPrint('Error subscribing to characteristic: $backtrace');
    }
  }

  Widget buildUuid(BuildContext context) {
    String uuid = '0x${widget.characteristic.uuid.str.toUpperCase()}';
    return Text(uuid, style: const TextStyle(fontSize: 13));
  }

  Widget buildValue(BuildContext context) {
    String data = _value.toString();
    return Text(data, style: const TextStyle(fontSize: 13, color: Colors.grey));
  }

  Widget buildReadButton(BuildContext context) {
    return TextButton(
      child: const Text('Read'),
      onPressed: () async {
        await onReadPressed();
        setState(() {});
      },
    );
  }

  Widget buildWriteButton(BuildContext context) {
    bool withoutResp = widget.characteristic.properties.writeWithoutResponse;
    return TextButton(
      child: Text(withoutResp ? 'WriteNoResp' : 'Write'),
      onPressed: () async {
        await onWritePressed();
        setState(() {});
      },
    );
  }

  Widget buildSubscribeButton(BuildContext context) {
    bool isNotifying = widget.characteristic.isNotifying;
    return TextButton(
      child: Text(isNotifying ? 'Unsubscribe' : 'Subscribe'),
      onPressed: () async {
        await onSubscribePressed();
        setState(() {});
      },
    );
  }

  Widget buildButtonRow(BuildContext context) {
    bool read = widget.characteristic.properties.read;
    bool write = widget.characteristic.properties.write;
    bool notify = widget.characteristic.properties.notify;
    bool indicate = widget.characteristic.properties.indicate;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (read) buildReadButton(context),
        if (write) buildWriteButton(context),
        if (notify || indicate) buildSubscribeButton(context),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: ListTile(
        title: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Characteristic',
              style: TextStyle(color: Theme.of(context).primaryColor),
            ),
            buildUuid(context),
            buildValue(context),
          ],
        ),
        subtitle: buildButtonRow(context),
        contentPadding: const EdgeInsets.all(0.0),
      ),
      children: widget.descriptorTiles,
    );
  }
}
