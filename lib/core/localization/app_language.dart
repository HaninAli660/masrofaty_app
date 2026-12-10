import 'package:flutter/material.dart';

final appLocale = ValueNotifier<Locale>(const Locale('ar'));
final selectedCurrency = ValueNotifier<String>('EGP');
final egpExchangeRate = ValueNotifier<double>(1);

String textFor(BuildContext context, String arabic, String english) =>
    Localizations.localeOf(context).languageCode == 'ar' ? arabic : english;
