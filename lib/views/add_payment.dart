import 'package:flutter/material.dart';
import 'package:pay_ledger/services/hive.dart';
import 'package:pay_ledger/utils/utils.dart';

class AddPaymentView extends StatefulWidget {
  final String customerId; // <-- yaha add karo

  const AddPaymentView({super.key, required this.customerId});

  @override
  State<AddPaymentView> createState() => _AddPaymentViewState();
}

class _AddPaymentViewState extends State<AddPaymentView> {
  TextEditingController amountController = TextEditingController();
  TextEditingController currencyController = TextEditingController();
  TextEditingController rateController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Payments"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Amount Received",
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: currencyController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Currency",
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: rateController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Currency Rate At The Time",
              ),
            ),
            const SizedBox(height: 30),
            AppButton(
              text: "Add Payment",
              onPressed: () async {
                final amount = double.tryParse(amountController.text);
                final rate = double.tryParse(rateController.text);
                final currency = currencyController.text.trim();

                if (amount == null || rate == null || currency.isEmpty) {
                  Utils.showSnackBar(context, "Please fill all fields correctly");
                  return;
                }

                await HiveService.addPayment(
                  customerId: widget.customerId, // <-- yaha use karo
                  amount: amount,
                  currency: currency,
                  rate: rate,
                );

                Utils.showSnackBar(context, "Payment added successfully");
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

