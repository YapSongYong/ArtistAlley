import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../colorcodes.dart';
import '../testuser.dart';
import '../common_widgets.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notifications = false;
  bool transactions = false;
  bool promotions = false;
  bool upcomingEvents = false;

  // Uses logged-in user's UID, falls back to testUserId if not logged in
  String get currentUid =>
      FirebaseAuth.instance.currentUser?.uid ?? testUserId;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    if (currentUid.isEmpty) return;

    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(currentUid)
        .get();

    if (doc.exists && mounted) {
      final data = doc.data();
      setState(() {
        notifications = data?['notifications'] ?? true;
        transactions = data?['transactions'] ?? true;
        promotions = data?['promotions'] ?? false;
        upcomingEvents = data?['upcomingEvents'] ?? true;
      });
    }
  }

  Future<void> saveSetting(String fieldName, bool newValue) async {
    if (currentUid.isEmpty) return;

    await FirebaseFirestore.instance
        .collection('Users')
        .doc(currentUid)
        .set({
      fieldName: newValue,
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: customGold[200],
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                const CustomTopBar(
                  title: 'A p p   S e t t i n g s',
                  isProfilePage: true,
                ),
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: customGold[400],
                    border: Border.all(color: Colors.black, width: 1.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Notification Settings",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _buildSwitchTile("Notifications", notifications, (val) {
                        setState(() => notifications = val);
                        saveSetting('notifications', val);
                      }),
                      _buildSwitchTile("Transactions", transactions, (val) {
                        setState(() => transactions = val);
                        saveSetting('transactions', val);
                      }),
                      _buildSwitchTile("Promotions", promotions, (val) {
                        setState(() => promotions = val);
                        saveSetting('promotions', val);
                      }),
                      _buildSwitchTile("Upcoming Events", upcomingEvents, (val) {
                        setState(() => upcomingEvents = val);
                        saveSetting('upcomingEvents', val);
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // Return Button
                GestureDetector(
                  onTap: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacementNamed(context, '/home');
                    }
                  },
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: customGold[600],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.black, width: 1.5),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.undo, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "RETURN",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
      String title, bool value, ValueChanged<bool> onChanged) {
    return Container(
      height: 48,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: customGold[300],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: Colors.green,
          ),
        ],
      ),
    );
  }
}