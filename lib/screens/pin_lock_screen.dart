import 'package:flutter/material.dart';

import '../security/pin_lock_service.dart';

enum PinLockMode {
  setup,
  unlock,
}

class PinLockScreen extends StatefulWidget {
  final PinLockMode mode;
  final VoidCallback? onUnlocked;

  const PinLockScreen({
    super.key,
    required this.mode,
    this.onUnlocked,
  });

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final PinLockService _service = PinLockService();
  final TextEditingController _pin = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    final value = _pin.text.trim();

    if (value.length < 4) {
      _show('PIN must be at least 4 digits');
      return;
    }

    setState(() => _busy = true);

    if (widget.mode == PinLockMode.setup) {
      await _service.setPin(value);

      if (mounted) Navigator.pop(context, true);
      return;
    }

    final ok = await _service.verifyPin(value);

    if (ok) {
      widget.onUnlocked?.call();
    } else {
      _show('Wrong PIN');
    }

    if (mounted) {
      setState(() => _busy = false);
    }
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final setup = widget.mode == PinLockMode.setup;

    return Scaffold(
      appBar: AppBar(
        title: Text(setup ? 'Set PIN' : 'Unlock'),
        automaticallyImplyLeading: setup,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _pin,
            obscureText: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'PIN'),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(setup ? 'Save PIN' : 'Unlock'),
          ),
        ],
      ),
    );
  }
}
