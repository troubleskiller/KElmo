import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bluetooth_comm/bluetooth/bluetooth_manager.dart';
import 'package:bluetooth_comm/ui/device_list_screen.dart';
import 'package:bluetooth_comm/ui/device_control_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => BluetoothManager(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '蓝牙通信助手',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const DeviceListScreen(),
      routes: {'/control': (context) => const DeviceControlScreen()},
    );
  }
}
