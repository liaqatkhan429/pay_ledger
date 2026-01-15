import 'package:flutter/material.dart';
import 'package:pay_ledger/services/hive.dart';
import 'package:pay_ledger/utils/utils.dart';

class AddCustomerView extends StatefulWidget {
  const AddCustomerView({super.key});

  @override
  State<AddCustomerView> createState() => _AddCustomerViewState();
}

class _AddCustomerViewState extends State<AddCustomerView> {
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add customer"),
      ),
      body: Column(
        children: [
          SizedBox(height: 40,),
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              hintText: "Enter name"
            ),
          ),
          SizedBox(height: 40,),
          TextField(
            controller: phoneController,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              hintText: "Enter phone"
            ),
          ),
          SizedBox(height: 40,),
          AppButton(text: "Add customer", onPressed: (){

            if(nameController.text.isEmpty){
              Utils.showSnackBar(context, "Fill the name field");
              return;
            }
            if(phoneController.text.isEmpty){
              Utils.showSnackBar(context, "Fill the phone field");
              return;
            }
            try{
              HiveService.addCustomer(
                  name: nameController.text,
                  phone: phoneController.text,
              );
              Utils.showSnackBar(context, "Customer added");
              //clear
              nameController.clear();
              phoneController.clear();
            }catch(e){
              Utils.showSnackBar(context, e.toString());
            }
          })
        ],
      ),
    );
  }
}
