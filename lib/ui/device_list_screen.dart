import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bluetooth_comm/bluetooth/bluetooth_manager.dart';
import 'package:bluetooth_comm/bluetooth/bluetooth_device_model.dart';
import 'package:bluetooth_comm/ui/connection_status.dart';
import 'package:bluetooth_comm/ui/device_control_screen.dart';

class DeviceListScreen extends StatefulWidget {
  const DeviceListScreen({super.key});

  @override
  State<DeviceListScreen> createState() => _DeviceListScreenState();
}

class _DeviceListScreenState extends State<DeviceListScreen> {
  bool isScanning = false;

  @override
  Widget build(BuildContext context) {
    final bluetoothManager = Provider.of<BluetoothManager>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('蓝牙设备列表'),
        actions: [
          StreamBuilder<bool>(
            stream: bluetoothManager.connectionStatus,
            builder: (context, snapshot) {
              if (snapshot.data == true) {
                return IconButton(
                  icon: const Icon(Icons.bluetooth_connected),
                  onPressed: () => bluetoothManager.disconnect(),
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const ConnectionStatusIndicator(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: () async {
                    setState(() => isScanning = true);
                    await bluetoothManager.scanDevices();
                    setState(() => isScanning = false);
                  },
                  child: const Text('扫描设备'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    bluetoothManager.stopScan();
                    setState(() => isScanning = false);
                  },
                  child: const Text('停止扫描'),
                ),
              ],
            ),
          ),
          if (isScanning) const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              itemCount: bluetoothManager.devices.length,
              itemBuilder: (context, index) {
                final device = bluetoothManager.devices[index];
                return ListTile(
                  leading: const Icon(Icons.bluetooth),
                  title: Text(device.name),
                  subtitle: Text(device.macAddress),
                  trailing: device.isConnected
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.circle_outlined),
                  onTap: () {
                    bluetoothManager.connectToDevice(device);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DeviceControlScreen(),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
