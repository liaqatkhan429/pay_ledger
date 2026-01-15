import 'package:hive/hive.dart';
import '../model/customer.dart';
import '../model/payment.dart';

class HiveService {
  static Box<CustomerModel> customerBox = Hive.box<CustomerModel>('customersBox');
  static Box<PaymentModel> paymentBox = Hive.box<PaymentModel>('paymentsBox');

  // --------- Customer ----------
  static Future<void> addCustomer({required String name, required String phone}) async {
    final customer = CustomerModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      phone: phone,
    );
    await customerBox.put(customer.id, customer);
  }

  static Future<void> updateCustomer({required CustomerModel customer, required String name, required String phone}) async {
    customer.name = name;
    customer.phone = phone;
    await customer.save();
  }

  static Future<void> deleteCustomer(CustomerModel customer) async {
    // Delete related payments
    final payments = paymentBox.values.where((p) => p.customerId == customer.id).toList();
    for (final p in payments) {
      await p.delete();
    }
    await customer.delete();
  }

  // --------- Payment ----------
  static Future<void> addPayment({
    required String customerId,
    required double amount,
    required String currency,
    required double rate,
  }) async {
    final payment = PaymentModel(
      customerId: customerId,
      date: DateTime.now(),          // System date & time
      amount: amount,
      currency: currency,
      rate: rate, amountInPKR: rate * amount,
    );

    await paymentBox.add(payment);   // Hive auto key
  }


  static Future<void> updatePayment(PaymentModel payment, {required double amount, required String currency, required double rate, DateTime? date}) async {
    payment.amount = amount;
    payment.currency = currency;
    payment.rate = rate;
    payment.date = date ?? payment.date;
    payment.amountInPKR = amount * rate;
    await payment.save();
  }

  static Future<void> deletePayment(PaymentModel payment) async {
    await payment.delete();
  }

  // --------- Streams for real-time updates ----------
  static Stream<List<CustomerModel>> getCustomersStream() async* {
    final box = Hive.box<CustomerModel>('customersBox');
    yield box.values.toList();
    yield* box.watch().map((_) => box.values.toList());
  }

  static Stream<List<PaymentModel>> getPaymentsStream(String customerId) async* {
    final box = Hive.box<PaymentModel>('paymentsBox');
    yield box.values.where((p) => p.customerId == customerId).toList();
    yield* box.watch().map((_) => box.values.where((p) => p.customerId == customerId).toList());
  }
}
