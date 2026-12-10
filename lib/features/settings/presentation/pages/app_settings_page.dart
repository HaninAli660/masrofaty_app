import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/services/currency_api_service.dart';

class AppSettingsPage extends StatefulWidget {
  const AppSettingsPage({super.key});
  @override
  State<AppSettingsPage> createState() => _AppSettingsPageState();
}
class _AppSettingsPageState extends State<AppSettingsPage> {
  final _api = CurrencyApiService();
  bool _loading = false;
  String? _message;
  Future<void> _setCurrency(String code) async {
    selectedCurrency.value = code;
    await Hive.box('settings').put('currency', code);
    await _refreshRate();
  }
  Future<void> _refreshRate() async {
    setState(() => _loading = true);
    try {
      egpExchangeRate.value = await _api.egpRateFor(selectedCurrency.value);
      if (mounted) setState(() => _message = null);
    } catch (_) {
      if (mounted) setState(() => _message = textFor(context,
        'تعذر تحديث سعر الصرف. تحققي من الإنترنت وحاولي مجدداً.',
        'Could not refresh exchange rates. Check your connection and try again.'));
    } finally { if (mounted) setState(() => _loading = false); }
  }
  Future<void> _setLanguage(String code) async {
    appLocale.value = Locale(code);
    await Hive.box('settings').put('locale', code);
  }
  @override
  void initState() { super.initState(); if (selectedCurrency.value != 'EGP') _refreshRate(); }
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(appBar: AppBar(title: Text(ar ? 'الإعدادات' : 'Settings')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(ar ? 'التفضيلات' : 'Preferences', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(ar ? 'لغة التطبيق' : 'App language', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(initialValue: ar ? 'ar' : 'en', decoration: InputDecoration(labelText: ar ? 'اللغة' : 'Language'),
            items: const [DropdownMenuItem(value: 'ar', child: Text('العربية')), DropdownMenuItem(value: 'en', child: Text('English'))],
            onChanged: (value) { if (value != null) _setLanguage(value); }),
          const SizedBox(height: 20), Text(ar ? 'عملة العرض' : 'Display currency', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ValueListenableBuilder<String>(valueListenable: selectedCurrency, builder: (context, code, _) => DropdownButtonFormField<String>(
            initialValue: code, decoration: InputDecoration(labelText: ar ? 'العملة' : 'Currency'),
            items: const [
              DropdownMenuItem(value: 'EGP', child: Text('EGP — جنيه مصري')),
              DropdownMenuItem(value: 'USD', child: Text('USD — US Dollar')),
              DropdownMenuItem(value: 'SAR', child: Text('SAR — ريال سعودي')),
              DropdownMenuItem(value: 'EUR', child: Text('EUR — Euro')),
              DropdownMenuItem(value: 'AED', child: Text('AED — درهم إماراتي')),
            ], onChanged: (value) { if (value != null) _setCurrency(value); })),
          const SizedBox(height: 10),
          ValueListenableBuilder<double>(valueListenable: egpExchangeRate, builder: (context, rate, _) => Row(children: [
            const Icon(Icons.currency_exchange, size: 20), const SizedBox(width: 8),
            Expanded(child: Text((ar ? '١ جنيه مصري = ' : '1 EGP = ') + rate.toStringAsFixed(4) + ' ' + selectedCurrency.value)),
            IconButton(onPressed: _loading ? null : _refreshRate, tooltip: ar ? 'تحديث السعر' : 'Refresh rate',
              icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh)),
          ])),
          if (_message != null) Text(_message!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          Text(ar ? 'أسعار الصرف المباشرة عبر ExchangeRate API.' : 'Live exchange rates via ExchangeRate API.', style: Theme.of(context).textTheme.bodySmall),
        ]))),
        const SizedBox(height: 24), Text(ar ? 'عن التطبيق' : 'About', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.savings_outlined)), title: const Text('Masrofaty'),
          subtitle: Text(ar ? 'إدارة أموالك ببساطة' : 'A friendly way to manage your money'), trailing: const Text('1.0.0'))),
      ]));
  }
}
