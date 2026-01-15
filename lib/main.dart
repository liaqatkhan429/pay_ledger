import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:pay_ledger/views/onboarding.dart';

import 'model/customer.dart';
import 'model/payment.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(CustomerModelAdapter());
  Hive.registerAdapter(PaymentModelAdapter());

  await Hive.openBox<CustomerModel>('customersBox');
  await Hive.openBox<PaymentModel>('paymentsBox');

  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OnboardingView(),
    );
  }
}

