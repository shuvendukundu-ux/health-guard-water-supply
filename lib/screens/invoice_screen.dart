import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:printing/printing.dart';

class InvoiceScreen extends StatelessWidget {
final String orderId;

const InvoiceScreen({
super.key,
required this.orderId,
});

Future<pw.Document> generateInvoice() async {

final firestore = FirebaseFirestore.instance;

final orderDoc =
await firestore.collection("orders").doc(orderId).get();

final order =
orderDoc.data() as Map<String, dynamic>;

final customerDoc = await firestore
.collection("customers")
.doc(order["customerId"])
.get();

final customer =
customerDoc.data() as Map<String, dynamic>;

final pdf = pw.Document();

final logo = await imageFromAssetBundle(
"assets/images/logo.png",
);
pdf.addPage(
pw.MultiPage(
pageFormat: PdfPageFormat.a4,
margin: const pw.EdgeInsets.all(20),

build: (context) => [

pw.Row(
crossAxisAlignment: pw.CrossAxisAlignment.start,
children: [

pw.Container(
width: 70,
height: 70,
child: pw.Image(logo),
),

pw.SizedBox(width: 15),

pw.Expanded(
child: pw.Column(
crossAxisAlignment:
pw.CrossAxisAlignment.start,
children: [

pw.Text(
"KUNDU ENTERPRISE",
style: pw.TextStyle(
fontSize: 24,
fontWeight: pw.FontWeight.bold,
),
),

pw.Text(
"20 Litre Drinking Water Supplier",
style: const pw.TextStyle(
fontSize: 12,
),
),

pw.Text(
"ESTD. 2012",
style: const pw.TextStyle(
fontSize: 10,
),
),

],
),
),

pw.Column(
crossAxisAlignment:
pw.CrossAxisAlignment.end,
children: [

pw.Text(
"INVOICE",
style: pw.TextStyle(
fontSize: 26,
fontWeight: pw.FontWeight.bold,
),
),

pw.SizedBox(height: 5),

pw.Text(
"Invoice No : $orderId",
),

pw.Text(
"Date : ${DateTime.now()}",
),

],
),

],
),

pw.Divider(),

pw.SizedBox(height: 15),

pw.Text(
"Customer Details",
style: pw.TextStyle(
fontSize: 16,
fontWeight: pw.FontWeight.bold,
),
),

pw.SizedBox(height: 10),

pw.Text(
"Name : ${customer["name"] ?? ""}",
),

pw.Text(
"Phone : ${customer["phone"] ?? ""}",
),

pw.Text(
"Address : ${customer["address"] ?? ""}",
),

pw.SizedBox(height: 20),
pw.Table(
border: pw.TableBorder.all(
color: PdfColors.grey700,
width: 1,
),
columnWidths: {
0: const pw.FlexColumnWidth(4),
1: const pw.FlexColumnWidth(2),
2: const pw.FlexColumnWidth(2),
3: const pw.FlexColumnWidth(2),
},
children: [

pw.TableRow(
decoration: const pw.BoxDecoration(
color: PdfColors.grey300,
),
children: [

pw.Padding(
padding: const pw.EdgeInsets.all(8),
child: pw.Text(
"Product",
style: pw.TextStyle(
fontWeight: pw.FontWeight.bold,
),
),
),

pw.Padding(
padding: const pw.EdgeInsets.all(8),
child: pw.Text(
"Qty",
textAlign: pw.TextAlign.center,
style: pw.TextStyle(
fontWeight: pw.FontWeight.bold,
),
),
),

pw.Padding(
padding: const pw.EdgeInsets.all(8),
child: pw.Text(
"Rate",
textAlign: pw.TextAlign.center,
style: pw.TextStyle(
fontWeight: pw.FontWeight.bold,
),
),
),

pw.Padding(
padding: const pw.EdgeInsets.all(8),
child: pw.Text(
"Amount",
textAlign: pw.TextAlign.center,
style: pw.TextStyle(
fontWeight: pw.FontWeight.bold,
),
),
),
],
),

pw.TableRow(
children: [

pw.Padding(
padding: const pw.EdgeInsets.all(8),
child: pw.Text(
order["productName"] ?? "",
),
),

pw.Padding(
padding: const pw.EdgeInsets.all(8),
child: pw.Text(
"${order["quantity"]}",
textAlign: pw.TextAlign.center,
),
),

pw.Padding(
padding: const pw.EdgeInsets.all(8),
child: pw.Text(
"₹${order["rate"]}",
textAlign: pw.TextAlign.center,
),
),

pw.Padding(
padding: const pw.EdgeInsets.all(8),
child: pw.Text(
"₹${order["amount"]}",
textAlign: pw.TextAlign.center,
),
),
],
),
],
),

pw.SizedBox(height: 20),

pw.Align(
alignment: pw.Alignment.centerRight,
child: pw.Container(
width: 220,
child: pw.Column(
children: [

pw.Row(
mainAxisAlignment:
pw.MainAxisAlignment.spaceBetween,
children: [
pw.Text("Total Amount"),
pw.Text("₹${order["amount"]}"),
],
),

pw.SizedBox(height: 5),

pw.Row(
mainAxisAlignment:
pw.MainAxisAlignment.spaceBetween,
children: [
pw.Text("Paid"),
pw.Text("₹${order["paid"] ?? 0}"),
],
),

pw.SizedBox(height: 5),

pw.Row(
mainAxisAlignment:
pw.MainAxisAlignment.spaceBetween,
children: [
pw.Text("Due"),
pw.Text("₹${order["due"] ?? 0}"),
],
),

pw.Divider(),

pw.Row(
mainAxisAlignment:
pw.MainAxisAlignment.spaceBetween,
children: [
pw.Text(
"Payment Method",
style: pw.TextStyle(
fontWeight: pw.FontWeight.bold,
),
),
pw.Text(
order["paymentMethod"] ?? "Cash",
),
],
),
],
),
),
),

pw.SizedBox(height: 30),
  pw.Divider(),

  pw.SizedBox(height: 20),

  pw.Text(
    "Delivered By : ${order["deliveryBoyName"] ?? ""}",
    style: pw.TextStyle(
      fontSize: 12,
    ),
  ),

  pw.SizedBox(height: 30),

  pw.Center(
    child: pw.Text(
      "Thank You For Your Business!",
      style: pw.TextStyle(
        fontSize: 18,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
  ),

  pw.SizedBox(height: 8),

  pw.Center(
    child: pw.Text(
      "KUNDU ENTERPRISE",
      style: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
      ),
    ),
  ),

  pw.Center(
    child: pw.Text(
      "ESTD. 2012",
    ),
  ),

  pw.Center(
    child: pw.Text(
      "20 Litre Drinking Water Supplier",
    ),
  ),

],
),
);

return pdf;
}

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text("Invoice Preview"),
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
    ),

    body: FutureBuilder<pw.Document>(
      future: generateInvoice(),

      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return PdfPreview(
          build: (format) async =>
              snapshot.data!.save(),

          allowPrinting: true,
          allowSharing: true,

          canChangePageFormat: false,
          canChangeOrientation: false,

          pdfFileName:
          "Invoice_$orderId.pdf",
        );
      },
    ),
  );
}
}