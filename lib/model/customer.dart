import 'package:hive/hive.dart';

part 'customer.g.dart';

@HiveType(typeId: 0)
class CustomerModel extends HiveObject {

  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String phone;

  CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
  });
}
