import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../services/customer_service.dart';

class AddCustomerScreen extends StatefulWidget {
  final Customer? customer;

  const AddCustomerScreen({
    super.key,
    this.customer,
  });

  @override
  State<AddCustomerScreen> createState() =>
      _AddCustomerScreenState();
}

class _AddCustomerScreenState
    extends State<AddCustomerScreen> {
final _formKey = GlobalKey<FormState>();

final _nameController = TextEditingController();
final _phoneController = TextEditingController();
final _addressController = TextEditingController();
final _dueController = TextEditingController();

final _jar20RateController =
TextEditingController(text: "50");

final _bottle1RateController =
TextEditingController(text: "20");

final _bottle2RateController =
TextEditingController(text: "35");

final _bottle500RateController =
TextEditingController(text: "10");

final _dispenserRateController =
TextEditingController(text: "0");

final _jarBalanceController =
TextEditingController(text: "0");

final CustomerService _customerService =
CustomerService();

bool get isEdit => widget.customer != null;

@override
void initState() {
super.initState();

if (isEdit) {
_nameController.text = widget.customer!.name;
_phoneController.text = widget.customer!.phone;
_addressController.text =
widget.customer!.address;
_dueController.text =
widget.customer!.previousDue.toString();

_jar20RateController.text =
    widget.customer!.jar20Rate.toString();

_bottle1RateController.text =
    widget.customer!.bottle1Rate.toString();

_bottle2RateController.text =
    widget.customer!.bottle2Rate.toString();

_bottle500RateController.text =
    widget.customer!.bottle500Rate.toString();

_dispenserRateController.text =
    widget.customer!.dispenserRate.toString();

_jarBalanceController.text =
widget.customer!.emptyJarBalance.toString();
}
}

@override
void dispose() {
_nameController.dispose();
_phoneController.dispose();
_addressController.dispose();
_dueController.dispose();
_jar20RateController.dispose();
_bottle1RateController.dispose();
_bottle2RateController.dispose();
_bottle500RateController.dispose();
_dispenserRateController.dispose();
_jarBalanceController.dispose();
super.dispose();
}

Future<void> saveCustomer() async {
if (!_formKey.currentState!.validate()) return;

final customer = Customer(
  id: isEdit ? widget.customer!.id : "",
  name: _nameController.text.trim(),
  phone: _phoneController.text.trim(),
  address: _addressController.text.trim(),

  previousDue:
  double.tryParse(_dueController.text) ?? 0,

  jar20Rate:
  double.tryParse(_jar20RateController.text) ?? 50,

  bottle1Rate:
  double.tryParse(_bottle1RateController.text) ?? 20,

  bottle2Rate:
  double.tryParse(_bottle2RateController.text) ?? 35,

  bottle500Rate:
  double.tryParse(_bottle500RateController.text) ?? 10,

  dispenserRate:
  double.tryParse(_dispenserRateController.text) ?? 0,

  emptyJarBalance:
  int.tryParse(_jarBalanceController.text) ?? 0,
);
if (isEdit) {
await _customerService.updateCustomer(customer);
} else {
await _customerService.addCustomer(customer);
}

if (!mounted) return;

Navigator.pop(context);
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Text(
isEdit ? "Edit Customer" : "Add Customer",
),
backgroundColor: Colors.blue,
foregroundColor: Colors.white,
),
body: Padding(
padding: const EdgeInsets.all(16),
child: Form(
key: _formKey,
child: ListView(
children: [
TextFormField(
controller: _nameController,
decoration: const InputDecoration(
labelText: "Customer Name",
border: OutlineInputBorder(),
),
validator: (value) {
if (value == null ||
value.trim().isEmpty) {
return "Enter customer name";
}
return null;
},
),

const SizedBox(height: 15),

TextFormField(
controller: _phoneController,
decoration: const InputDecoration(
labelText: "Phone Number",
border: OutlineInputBorder(),
),
),

const SizedBox(height: 15),

TextFormField(
controller: _addressController,
decoration: const InputDecoration(
labelText: "Address",
border: OutlineInputBorder(),
),
),

const SizedBox(height: 15),

TextFormField(
controller: _dueController,
keyboardType: TextInputType.number,
decoration: const InputDecoration(
labelText: "Previous Due",
border: OutlineInputBorder(),
),
),

const SizedBox(height: 15),
  const Text(
    "Product-wise Rate",
    style: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  ),

  const SizedBox(height: 15),

  TextFormField(
    controller: _jar20RateController,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: "20L Jar Rate",
      border: OutlineInputBorder(),
    ),
  ),

  const SizedBox(height: 15),

  TextFormField(
    controller: _bottle1RateController,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: "1L Bottle Rate",
      border: OutlineInputBorder(),
    ),
  ),

  const SizedBox(height: 15),

  TextFormField(
    controller: _bottle2RateController,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: "2L Bottle Rate",
      border: OutlineInputBorder(),
    ),
  ),

  const SizedBox(height: 15),

  TextFormField(
    controller: _bottle500RateController,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: "500ml Bottle Rate",
      border: OutlineInputBorder(),
    ),
  ),

  const SizedBox(height: 15),

  TextFormField(
    controller: _dispenserRateController,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: "Dispenser Rate",
      border: OutlineInputBorder(),
    ),
  ),

  const SizedBox(height: 15),

  TextFormField(
    controller: _jarBalanceController,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: "Empty Jar Balance",
      border: OutlineInputBorder(),
    ),
    validator: (value) {
      if (value == null || value.trim().isEmpty) {
        return "Enter empty jar balance";
      }
      return null;
    },
  ),

  const SizedBox(height: 30),

  SizedBox(
    height: 50,
    child: ElevatedButton.icon(
      onPressed: saveCustomer,
      icon: Icon(
        isEdit ? Icons.save : Icons.person_add,
      ),
      label: Text(
        isEdit
            ? "UPDATE CUSTOMER"
            : "SAVE CUSTOMER",
        style: const TextStyle(
          fontSize: 18,
        ),
      ),
    ),
  ),
],
),
),
),
);
}
}