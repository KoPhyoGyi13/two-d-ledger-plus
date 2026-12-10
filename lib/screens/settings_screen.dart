import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/settings_scope.dart';
import '../security/pin_lock_service.dart';
import 'backup_screen.dart';
import 'payment_screen.dart';
import 'pin_lock_screen.dart';
import 'printer_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PinLockService _pin = PinLockService();
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final value = await _pin.hasPin();

    if (mounted) {
      setState(() => _hasPin = value);
    }
  }

  void _push(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Future<void> _setPin() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PinLockScreen(mode: PinLockMode.setup),
      ),
    );
    await _loadPin();
  }

  Future<void> _clearPin() async {
    await _pin.clearPin();
    await _loadPin();
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);

    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(L10n.t('settings')),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(L10n.t('language'),
                  style: Theme.of(context).textTheme.titleMedium),
              Card(
                child: Column(
                  children: [
                    RadioListTile<AppLang>(
                      value: AppLang.my,
                      groupValue: settings.language,
                      title: const Text('မြန်မာ'),
                      onChanged: (v) {
                        if (v != null) settings.setLanguage(v);
                      },
                    ),
                    RadioListTile<AppLang>(
                      value: AppLang.en,
                      groupValue: settings.language,
                      title: const Text('English'),
                      onChanged: (v) {
                        if (v != null) settings.setLanguage(v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(L10n.t('theme'),
                  style: Theme.of(context).textTheme.titleMedium),
              Card(
                child: Column(
                  children: [
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.light,
                      groupValue: settings.themeMode,
                      title: const Text('Light'),
                      onChanged: (v) {
                        if (v != null) settings.setThemeMode(v);
                      },
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.dark,
                      groupValue: settings.themeMode,
                      title: const Text('Dark'),
                      onChanged: (v) {
                        if (v != null) settings.setThemeMode(v);
                      },
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.system,
                      groupValue: settings.themeMode,
                      title: const Text('System'),
                      onChanged: (v) {
                        if (v != null) settings.setThemeMode(v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Card(
                icon: Icons.print_outlined,
                title: 'Printer',
                subtitle: 'Bluetooth thermal printer',
                onTap: () => _push(const PrinterScreen()),
              ),
              _Card(
                icon: Icons.payments_outlined,
                title: 'Payments',
                subtitle: 'Customer paid amounts and balance',
                onTap: () => _push(const PaymentScreen()),
              ),
              _Card(
                icon: Icons.backup_outlined,
                title: 'Backup / Export',
                subtitle: 'JSON backup and CSV export',
                onTap: () => _push(const BackupScreen()),
              ),
              _Card(
                icon: _hasPin ? Icons.lock : Icons.lock_open,
                title: _hasPin ? 'PIN enabled' : 'PIN disabled',
                subtitle: 'Set app opening PIN',
                onTap: _setPin,
              ),
              if (_hasPin)
                OutlinedButton.icon(
                  onPressed: _clearPin,
                  icon: const Icon(Icons.lock_open),
                  label: const Text('Disable PIN'),
                ),
              const SizedBox(height: 12),
              const Card(
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('2D Ledger Plus'),
                  subtitle: Text('Version 1.0.0'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _Card({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
