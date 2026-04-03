import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

import 'blood_request_screen.dart';
import 'login_screen.dart';
import '../services/model/blood_request_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final currentUser = FirebaseAuth.instance.currentUser;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  void _makePhoneCall(String phone) async {
    final Uri uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _openWhatsApp(String phone) async {
    String cleanPhone = phone.replaceAll("+", "").replaceAll(" ", "");
    if (!cleanPhone.startsWith("88")) cleanPhone = "88$cleanPhone";

    final Uri uri = Uri.parse(
      "https://wa.me/$cleanPhone?text=I%20need%20blood%20help",
    );

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _moveToRequestScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateRequestScreen()),
    );
  }

  void _deleteRequest(String docId) async {
    await FirebaseFirestore.instance
        .collection("blood_requests")
        .doc(docId)
        .delete();
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f6f6),

      /// APP BAR (ONLY TITLE + LOGOUT)
      appBar: AppBar(
        backgroundColor: Colors.red,
        elevation: 0,
        title: const Text("🩸 Blood Donation"),

        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          )
        ],
      ),

      /// BODY
      body: Column(
        children: [

          /// 🔍 SEARCH BAR (UNDER APPBAR)
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toUpperCase().trim();
                });
              },
              decoration: InputDecoration(
                hintText: "Search Blood Group",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          /// LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("blood_requests")
                  .orderBy("createdAt", descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final blood = (data["bloodGroup"] ?? "")
                      .toString()
                      .toUpperCase();

                  return blood.contains(_searchQuery);
                }).toList();

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final request = BloodRequest.fromMap(
                      doc.data() as Map<String, dynamic>,
                      doc.id,
                    );

                    final isOwner =
                        currentUser?.uid == request.createdBy;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                          )
                        ],
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          /// HEADER
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  request.patientName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  request.bloodGroup,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          _infoRow(Icons.local_hospital,
                              "Hospital: ${request.hospital}"),
                          _infoRow(Icons.bloodtype,
                              "Bags: ${request.numberOfBag}"),
                          _infoRow(Icons.calendar_month,
                              "Date: ${request.requiredDate}"),
                          _infoRow(Icons.warning,
                              "Urgency: ${request.urgency}"),
                          _infoRow(Icons.phone,
                              "Phone: ${request.phone}"),

                          const SizedBox(height: 12),

                          /// DONATE BUTTON
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                  ),
                                  builder: (_) {
                                    return Padding(
                                      padding:
                                      const EdgeInsets.all(16),
                                      child: Column(
                                        mainAxisSize:
                                        MainAxisSize.min,
                                        children: [

                                          ListTile(
                                            leading: const Icon(
                                              Icons.call,
                                              color: Colors.green,
                                            ),
                                            title: const Text("Call Now"),
                                            onTap: () {
                                              Navigator.pop(context);
                                              _makePhoneCall(
                                                  request.phone);
                                            },
                                          ),

                                          ListTile(
                                            leading: const Icon(
                                              Icons.chat,
                                              color: Colors.green,
                                            ),
                                            title:
                                            const Text("WhatsApp"),
                                            onTap: () {
                                              Navigator.pop(context);
                                              _openWhatsApp(
                                                  request.phone);
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                              child: const Text(
                                "Donate Blood",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),


                          if (isOwner)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [

                                /// ✏️ EDIT
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CreateRequestScreen(
                                          docId: request.id,
                                          requestData: {
                                            "patientName": request.patientName,
                                            "bloodGroup": request.bloodGroup,
                                            "numberOfBag": request.numberOfBag,
                                            "requiredDate": request.requiredDate,
                                            "hospital": request.hospital,
                                            "urgency": request.urgency,
                                            "email": request.email,
                                            "phone": request.phone,
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                /// 🗑 DELETE
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteRequest(request.id!),
                                ),
                              ],
                            ),

                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      /// 🟢 FAB (TEXT BUTTON STYLE)
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.red,
        onPressed: _moveToRequestScreen,
        label: const Text("Request Blood"),
        icon: const Icon(Icons.bloodtype),
      ),
    );
  }
}