import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home_screen.dart';

class CreateRequestScreen extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? requestData;

  const CreateRequestScreen({
    super.key,
    this.docId,
    this.requestData,
  });

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _bags = TextEditingController();
  final _date = TextEditingController();
  final _hospital = TextEditingController();
  final _urgency = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  String? bloodGroup;

  final List<String> groups = [
    "A+",
    "A-",
    "B+",
    "B-",
    "AB+",
    "AB-",
    "O+",
    "O-"
  ];

  @override
  void initState() {
    super.initState();

    /// EDIT MODE AUTO FILL
    if (widget.requestData != null) {
      final d = widget.requestData!;
      _name.text = d["patientName"] ?? "";
      bloodGroup = d["bloodGroup"];
      _bags.text = d["numberOfBag"] ?? "";
      _date.text = d["requiredDate"] ?? "";
      _hospital.text = d["hospital"] ?? "";
      _urgency.text = d["urgency"] ?? "";
      _email.text = d["email"] ?? "";
      _phone.text = d["phone"] ?? "";
    }
  }

  Future<void> saveRequest() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    final data = {
      "patientName": _name.text.trim(),
      "bloodGroup": bloodGroup,
      "numberOfBag": _bags.text.trim(),
      "requiredDate": _date.text.trim(),
      "hospital": _hospital.text.trim(),
      "urgency": _urgency.text.trim(),
      "email": _email.text.trim(),
      "phone": _phone.text.trim(),
      "createdBy": user!.uid,
    };

    if (widget.docId == null) {
      /// CREATE
      await FirebaseFirestore.instance
          .collection("blood_requests")
          .add({
        ...data,
        "createdAt": FieldValue.serverTimestamp(),
      });
    } else {
      /// UPDATE
      await FirebaseFirestore.instance
          .collection("blood_requests")
          .doc(widget.docId)
          .update(data);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.docId == null
            ? "Request Created ❤️"
            : "Request Updated ❤️"),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  Widget input(TextEditingController c, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.red),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (v) =>
        v == null || v.trim().isEmpty ? "$label required" : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50,

      appBar: AppBar(
        backgroundColor: Colors.red,
        title: Text(
          widget.docId == null
              ? "Create Blood Request"
              : "Edit Blood Request",
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 10)
            ],
          ),

          child: Form(
            key: _formKey,
            child: Column(
              children: [

                const Icon(Icons.bloodtype,
                    size: 60, color: Colors.red),

                const SizedBox(height: 10),

                Text(
                  widget.docId == null
                      ? "Create Blood Request"
                      : "Update Blood Request",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                input(_name, "Patient Name", Icons.person),

                /// BLOOD GROUP DROPDOWN
                DropdownButtonFormField<String>(
                  value: bloodGroup,
                  decoration: InputDecoration(
                    labelText: "Blood Group",
                    prefixIcon: const Icon(Icons.bloodtype,
                        color: Colors.red),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: groups
                      .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ))
                      .toList(),
                  onChanged: (v) => setState(() => bloodGroup = v),
                  validator: (v) =>
                  v == null ? "Select blood group" : null,
                ),

                const SizedBox(height: 12),

                input(_bags, "Number of Bags", Icons.shopping_bag),
                input(_date, "Required Date", Icons.date_range),
                input(_hospital, "Hospital", Icons.local_hospital),
                input(_urgency, "Urgency", Icons.warning),
                input(_email, "Email", Icons.email),
                input(_phone, "Phone", Icons.phone),

                const SizedBox(height: 20),

                /// SAVE BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: saveRequest,
                    child: Text(
                      widget.docId == null
                          ? "Send Request ❤️"
                          : "Update Request ❤️",
                      style: const TextStyle(
                          color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}