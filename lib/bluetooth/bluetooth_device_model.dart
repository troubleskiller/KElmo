import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothDeviceModel {
  final BluetoothDevice device;
  final String name;
  final String macAddress;
  bool isConnected;

  BluetoothDeviceModel({
    required this.device,
    required this.name,
    required this.macAddress,
    this.isConnected = false,
  });

  @override
  String toString() {
    return "$name ($macAddress)";
  }
}
