import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../print/bluetooth_printer_service.dart';
import '../print/escpos_builder.dart';

class PrinterScreen extends StatefulWidget {
  const PrinterScreen({super.key});

  @override
  State<PrinterScreen> createState() => _PrinterScreenState();
}

class _PrinterScreenState extends State<PrinterScreen> {
  final BluetoothPrinterService _printer = BluetoothPrinterService();

  List<BluetoothInfo> _devices = [];
  bool _connected = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final devices = await _printer.pairedDevices;
    final connected = await _printer.isConnected;

    if (mounted) {
      setState(() {
        _devices = devices;
        _connected = connected;
        _loading = false;
      });
    }
  }

  Future<void> _connect(BluetoothInfo info) async {
    await _printer.connect(info.macAdress);
    await _reload();
  }

  Future<void> _disconnect() async {
    await _printer.disconnect();
    await _reload();
  }

  Future<void> _testPrint() async {
    final bytes = EscPosBuilder.textReceipt(
      title: '2D Ledger Plus',
      lines: [
        'Test print OK',
        DateTime.now().toIso8601String(),
      ],
    );

    final ok = await _printer.printBytes(bytes);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? 'Printed' : 'Print failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bluetooth Printer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading:
                        Icon(_connected ? Icons.print : Icons.print_disabled),
                    title: Text(_connected ? 'Connected' : 'Not connected'),
                    trailing: _connected
                        ? TextButton(
                            onPressed: _disconnect,
                            child: const Text('Disconnect'),
                          )
                        : null,
                  ),
                ),
                if (_connected) ...[
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _testPrint,
                    icon: const Icon(Icons.print),
                    label: const Text('Test Print'),
                  ),
                ],
                const SizedBox(height: 12),
                ..._devices.map(
                  (d) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.bluetooth),
                      title: Text(d.name),
                      subtitle: Text(d.macAdress),
                      onTap: () => _connect(d),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
