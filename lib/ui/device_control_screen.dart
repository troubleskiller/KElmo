import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bluetooth_comm/bluetooth/bluetooth_manager.dart';
import 'package:bluetooth_comm/ui/data_display.dart';
import 'package:bluetooth_comm/ui/data_input.dart';
import 'package:bluetooth_comm/ui/connection_status.dart';

class DeviceControlScreen extends StatelessWidget {
  const DeviceControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bluetoothManager = Provider.of<BluetoothManager>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('蓝牙通信控制'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            bluetoothManager.disconnect();
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const ConnectionStatusIndicator(),
            const SizedBox(height: 20),
            Expanded(
              child: DataDisplayPanel(bluetoothManager: bluetoothManager),
            ),
            const SizedBox(height: 20),
            DataInputPanel(bluetoothManager: bluetoothManager),
          ],
        ),
      ),
    );
  }
}
