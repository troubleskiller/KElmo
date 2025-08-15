import 'package:flutter/material.dart';
import 'package:bluetooth_comm/bluetooth/bluetooth_manager.dart';

class DataDisplayPanel extends StatelessWidget {
  final BluetoothManager bluetoothManager;

  const DataDisplayPanel({super.key, required this.bluetoothManager});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '接收数据',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: StreamBuilder<String>(
                  stream: bluetoothManager.receivedData,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return SingleChildScrollView(
                        child: Text(
                          snapshot.data!,
                          style: const TextStyle(fontSize: 16),
                        ),
                      );
                    }
                    return const Center(child: Text('等待数据...'));
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            StreamBuilder<String>(
              stream: bluetoothManager.sendStatus,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(
                    snapshot.data!,
                    style: const TextStyle(color: Colors.blue),
                  );
                }
                return const SizedBox();
              },
            ),
            StreamBuilder<String>(
              stream: bluetoothManager.errorMessage,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(
                    snapshot.data!,
                    style: const TextStyle(color: Colors.red),
                  );
                }
                return const SizedBox();
              },
            ),
          ],
        ),
      ),
    );
  }
}
