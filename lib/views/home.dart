import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pay_ledger/views/payment_screen.dart';
import 'package:provider/provider.dart';
import '../model/customer.dart';
import '../services/hive.dart';
import '../services/pdf.dart';
import 'add_customer.dart';

class CustomerListView extends StatefulWidget {
  const CustomerListView({super.key});

  @override
  State<CustomerListView> createState() => _CustomerListViewState();
}

class _CustomerListViewState extends State<CustomerListView> {
  TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return StreamProvider<List<CustomerModel>>.value(
      value: HiveService.getCustomersStream(),
      initialData: const [],
      catchError: (_, __) => [],
      child: Consumer<List<CustomerModel>>(
        builder: (context, customers, child) {
          final filteredCustomers = customers.where((c) {
            final name = c.name.toLowerCase();
            final phone = c.phone?.toLowerCase() ?? "";
            final query = searchQuery.toLowerCase();
            return name.contains(query) || phone.contains(query);
          }).toList();

          return Scaffold(
            backgroundColor: Colors.grey[100],
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Colors.black38,
              title: Row(
                children: [
                  const FaIcon(FontAwesomeIcons.peopleGroup, size: 28),
                  const SizedBox(width: 10),
                  Text(
                    "Customers",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold, fontSize: 22),
                  ),
                ],
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // ---- Search + Filter + PDF ----
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value;
                            });
                          },
                          decoration: InputDecoration(
                            prefixIcon:
                            const Icon(Icons.search, color: Colors.grey),
                            hintText: "Search customers...",
                            hintStyle: GoogleFonts.poppins(color: Colors.grey),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 0, horizontal: 16),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const FaIcon(
                              FontAwesomeIcons.sliders,
                              size: 20,
                              color: Colors.green),
                          onPressed: () {
                            // TODO: filter logic
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const FaIcon(
                              FontAwesomeIcons.filePdf,
                              size: 20,
                              color: Colors.red),
                            onPressed: () async {
                              final customers = Provider.of<List<CustomerModel>>(context, listen: false);
                              await PDFService.exportCustomersToPDF(context, customers);
                            }

                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ---- Customer List ----
                  Expanded(
                    child: filteredCustomers.isEmpty
                        ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          FaIcon(FontAwesomeIcons.user,
                              size: 80, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            "No customers found",
                            style: TextStyle(
                                fontSize: 18, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                        : ListView.builder(
                      itemCount: filteredCustomers.length,
                      itemBuilder: (context, index) {
                        final customer = filteredCustomers[index];
                        final firstLetter = customer.name.isNotEmpty
                            ? customer.name[0].toUpperCase()
                            : "?";

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PaymentsView(customer: customer),
                              ),
                            );
                          },
                          child: Container(
                            margin:
                            const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.indigo,
                                  Colors.indigo.shade200
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 16),
                              leading: CircleAvatar(
                                radius: 25,
                                backgroundColor: Colors.white,
                                child: Text(
                                  firstLetter,
                                  style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(
                                customer.name,
                                style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                              subtitle: Text(
                                customer.phone ?? "",
                                style: GoogleFonts.poppins(
                                    color: Colors.white70, fontSize: 14),
                              ),
                              trailing: PopupMenuButton<int>(
                                icon: const FaIcon(
                                  FontAwesomeIcons.ellipsisVertical,
                                  color: Colors.white,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                onSelected: (value) async {
                                  if (value == 1) {
                                    // Edit customer
                                    showDialog(
                                      context: context,
                                      builder: (_) {
                                        final nameController =
                                        TextEditingController(
                                            text: customer.name);
                                        final phoneController =
                                        TextEditingController(
                                            text: customer.phone);
                                        return AlertDialog(
                                          title:
                                          const Text("Edit Customer"),
                                          content: Column(
                                            mainAxisSize:
                                            MainAxisSize.min,
                                            children: [
                                              TextField(
                                                controller: nameController,
                                                decoration: const InputDecoration(
                                                    labelText: "Name",
                                                    border:
                                                    OutlineInputBorder()),
                                              ),
                                              const SizedBox(height: 10),
                                              TextField(
                                                controller: phoneController,
                                                decoration: const InputDecoration(
                                                    labelText: "Phone",
                                                    border:
                                                    OutlineInputBorder()),
                                              ),
                                            ],
                                          ),
                                          actions: [
                                            TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: const Text("Cancel")),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.green,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      8),
                                                ),
                                              ),
                                              onPressed: () async {
                                                await HiveService.updateCustomer(
                                                    customer: customer,
                                                    name: nameController.text
                                                        .trim(),
                                                    phone:
                                                    phoneController.text
                                                        .trim());
                                                Navigator.pop(context);
                                              },
                                              child: const Text("Save"),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  } else if (value == 2) {
                                    // Delete customer
                                    bool confirm = await showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text("Delete Customer"),
                                        content: const Text(
                                            "Are you sure you want to delete this customer and all payments?"),
                                        actions: [
                                          TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              child: const Text("Cancel")),
                                          TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: const Text("Delete")),
                                        ],
                                      ),
                                    );
                                    if (confirm) {
                                      await HiveService.deleteCustomer(customer);
                                    }
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 1,
                                    child: Row(
                                      children: const [
                                        FaIcon(FontAwesomeIcons.pen,
                                            color: Colors.green),
                                        SizedBox(width: 10),
                                        Text("Edit"),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 2,
                                    child: Row(
                                      children: const [
                                        FaIcon(FontAwesomeIcons.trash,
                                            color: Colors.red),
                                        SizedBox(width: 10),
                                        Text("Delete"),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            // ---- Bottom Center FAB ----
            floatingActionButtonLocation:
            FloatingActionButtonLocation.centerFloat,
            floatingActionButton: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 60,
              child: FloatingActionButton.extended(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AddCustomerView()),
                  );
                },
                backgroundColor: Colors.black38,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                label: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    FaIcon(FontAwesomeIcons.userPlus, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      "Add Customer",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}



