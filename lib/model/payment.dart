import 'package:hive/hive.dart';

part 'payment.g.dart';

@HiveType(typeId: 1)
class PaymentModel extends HiveObject {

  @HiveField(0)
  String customerId;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String currency;

  @HiveField(4)
  double rate;

  @HiveField(5)
  double amountInPKR;

  PaymentModel({
    required this.customerId,
    required this.date,
    required this.amount,
    required this.currency,
    required this.rate,
    required this.amountInPKR,
  });
}