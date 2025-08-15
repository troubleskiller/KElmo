import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' hide FlutterBluePlus;
import 'package:flutter_blue_plus_windows/flutter_blue_plus_windows.dart';
import 'package:hex/hex.dart';
import 'package:bluetooth_comm/utils/constants.dart';
import 'package:bluetooth_comm/bluetooth/bluetooth_device_model.dart';
import 'package:bluetooth_comm/bluetooth/error_handler.dart';

class BluetoothManager extends ChangeNotifier {
  static final BluetoothManager _instance = BluetoothManager._internal();
  factory BluetoothManager() => _instance;
  BluetoothManager._internal();

  final FlutterBluePlus flutterBlue = FlutterBluePlus();
  List<BluetoothDeviceModel> devices = [];
  BluetoothCharacteristic? txCharacteristic;
  BluetoothCharacteristic? rxCharacteristic;
  StreamSubscription<List<int>>? _dataSubscription;

  // 连接状态流
  final _connectionStatus = StreamController<bool>.broadcast();
  Stream<bool> get connectionStatus => _connectionStatus.stream;

  // 接收数据流
  final _receivedData = StreamController<String>.broadcast();
  Stream<String> get receivedData => _receivedData.stream;

  // 发送状态流
  final _sendStatus = StreamController<String>.broadcast();
  Stream<String> get sendStatus => _sendStatus.stream;

  // 错误信息流
  final _errorMessage = StreamController<String>.broadcast();
  Stream<String> get errorMessage => _errorMessage.stream;

  // 扫描设备
  Future<void> scanDevices() async {
    try {
      devices.clear();
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
      print('开始扫描蓝牙设备...');
      FlutterBluePlus.scanResults.listen((results) {
        for (ScanResult result in results) {
          if (!devices.any(
            (device) => device.macAddress == result.device.remoteId.toString(),
          )) {
            devices.add(
              BluetoothDeviceModel(
                device: result.device,
                name: result.device.platformName,
                macAddress: result.device.remoteId.toString(),
              ),
            );
          }
        }
        notifyListeners();
      });
    } catch (e) {
      _errorMessage.add("扫描失败: ${e.toString()}");
    }
  }

  // 停止扫描
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  // 连接设备
  Future<void> connectToDevice(BluetoothDeviceModel deviceModel) async {
    try {
      _sendStatus.add("正在连接 ${deviceModel.name}...");

      await deviceModel.device.connect(autoConnect: false);
      _connectionStatus.add(true);
      deviceModel.isConnected = true;
      print("连接成功: ${deviceModel.macAddress}");

      _sendStatus.add("发现服务中...");
      List<BluetoothService> services = await deviceModel.device
          .discoverServices();

      for (BluetoothService service in services) {
        var characteristics = service.characteristics;
        for (BluetoothCharacteristic c in characteristics) {
          if (c.properties.notify) {
            print(c.uuid);
          }
          if (c.properties.write) {
          }
          if (c.uuid == Guid('0000fff2-0000-1000-8000-00805f9b34fb')) {
          }
        }
      }
      print(123);
      print(txCharacteristic);
      print(rxCharacteristic);
      // if (txCharacteristic != null && rxCharacteristic != null) {
      //   _sendStatus.add("已连接 ${deviceModel.name}");

      //   // 监听接收数据
      //   _dataSubscription = rxCharacteristic!.value.listen((value) {
      //     final hexString = HEX.encode(value);
      //     final unpacked = ErrorHandler.unpackData(hexString);

      //     if (unpacked != null) {
      //       _receivedData.add(unpacked);
      //     } else {
      //       _errorMessage.add("校验失败，丢弃数据: $hexString");
      //     }
      //   });

      //   // 启用通知
      //   await rxCharacteristic!.setNotifyValue(true);
      // } else {
      //   _errorMessage.add("未找到通信特征");
      //   disconnect();
      // }
    } catch (e) {
      _errorMessage.add("连接失败: ${e.toString()}");
      disconnect();
    }
  }

  // 发送数据
  Future<void> sendData(String data) async {
    if (txCharacteristic == null) {
      _errorMessage.add("未建立连接");
      return;
    }

    try {
      final packagedData = ErrorHandler.packageData(data);
      final bytes = HEX.decode(packagedData);

      for (int i = 0; i < AppConstants.maxRetryCount; i++) {
        try {
          await txCharacteristic!.write(bytes);
          _sendStatus.add("发送成功: $data");
          return;
        } catch (e) {
          if (i == AppConstants.maxRetryCount - 1) {
            _errorMessage.add("发送失败: $data (重试次数用尽)");
          } else {
            _sendStatus.add("重试发送 ($i/${AppConstants.maxRetryCount})");
          }
        }
      }
    } catch (e) {
      _errorMessage.add("发送错误: ${e.toString()}");
    }
  }

  // 断开连接
  Future<void> disconnect() async {
    if (_dataSubscription != null) {
      await _dataSubscription!.cancel();
      _dataSubscription = null;
    }

    if (txCharacteristic != null) {
      txCharacteristic = null;
    }

    if (rxCharacteristic != null) {
      rxCharacteristic = null;
    }

    for (var device in devices) {
      if (device.isConnected) {
        await device.device.disconnect();
        device.isConnected = false;
      }
    }

    _connectionStatus.add(false);
    _sendStatus.add("已断开连接");
  }
}
