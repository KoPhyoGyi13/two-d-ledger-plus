import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class BluetoothPrinterService {
  Future<bool> get bluetoothEnabled async {
    return PrintBluetoothThermal.bluetoothEnabled;
  }

  Future<bool> get isConnected async {
    return PrintBluetoothThermal.connectionStatus;
  }

  Future<List<BluetoothInfo>> get pairedDevices async {
    return PrintBluetoothThermal.pairedBluetooths;
  }

  Future<bool> connect(String mac) async {
    return PrintBluetoothThermal.connect(macPrinterAddress: mac);
  }

  Future<bool> disconnect() async {
    return PrintBluetoothThermal.disconnect;
  }

  Future<bool> printBytes(List<int> bytes) async {
    return PrintBluetoothThermal.writeBytes(bytes);
  }
}
