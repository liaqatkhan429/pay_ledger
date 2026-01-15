import 'package:flutter/material.dart';
import 'package:pay_ledger/views/add_payment.dart';
import 'package:provider/provider.dart';
import '../model/customer.dart';
import '../model/payment.dart';
import '../services/hive.dart';
import '../utils/utils.dart';

class PaymentsView extends StatelessWidget {
  final CustomerModel customer;
  const PaymentsView({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    return StreamProvider<List<PaymentModel>>.value(
      value: HiveService.getPaymentsStream(customer.id),
      initialData: const [],
      catchError: (_, __) => [],
      child: Consumer<List<PaymentModel>>(
        builder: (context, payments, child) {
          return Scaffold(
            appBar: AppBar(title: Text("${customer.name} Payments")),
            body: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: payments.length,
              itemBuilder: (context, index) {
                final p = payments[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(
                        "${p.amount} ${p.currency} → ${p.amountInPKR.toStringAsFixed(2)} PKR"),
                    subtitle: Text("${p.date.toLocal()}".split(' ')[0]),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            // Add Edit Payment Dialog
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await HiveService.deletePayment(p);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            floatingActionButton: FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => AddPaymentView(customerId: customer.id)));
              },
            ),
          );
        },
      ),
    );
  }
}
