import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bluetooth_comm/bluetooth/bluetooth_manager.dart';

class DataInputPanel extends StatefulWidget {
  final BluetoothManager bluetoothManager;

  const DataInputPanel({super.key, required this.bluetoothManager});

  @override
  State<DataInputPanel> createState() => _DataInputPanelState();
}

class _DataInputPanelState extends State<DataInputPanel> {
  final TextEditingController _controller = TextEditingController();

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
              '发送数据',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: '输入要发送的数据',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    if (_controller.text.isNotEmpty) {
                      widget.bluetoothManager.sendData(_controller.text);
                      _controller.clear();
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('重发最后一条'),
                  onPressed: () {
                    // 实际应用中应存储最后发送的数据
                    widget.bluetoothManager.sendData("重发测试数据");
                  },
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.error_outline),
                  label: const Text('测试错误处理'),
                  onPressed: () {
                    widget.bluetoothManager.sendData("错误测试数据");
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
