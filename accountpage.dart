import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mad_group_project/Profile/avatarselector.dart';
import '../colorcodes.dart';
import 'avatars.dart';
import '../common_widgets.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool _isEditing = false;
  bool _isSaving = false;

  // Dynamically retrieve the logged-in user's UID
  String get currentUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _populateControllers(Map<String, dynamic> data) {
    _nameController.text = data['fullName'] ?? data['name'] ?? '';
    _usernameController.text = data['username'] ?? '';
    _emailController.text = data['email'] ?? '';
    _phoneController.text = data['phone'] ?? '';
    _dobController.text = data['dob'] ?? '';
    _genderController.text = data['gender'] ?? '';
    _bioController.text = data['bio'] ?? '';
  }

  Future<void> _saveProfile() async {
    if (currentUid.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      // Set with merge: true ensures avatarId and other fields are preserved
      await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUid)
          .set({
        'fullName': _nameController.text.trim(),
        'username': _usernameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'dob': _dobController.text.trim(),
        'gender': _genderController.text.trim(),
        'bio': _bioController.text.trim(),
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.black,
          ),
        );
        setState(() => _isEditing = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUid.isEmpty) {
      return Scaffold(
        backgroundColor: customGold[200],
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      // UPDATED HERE
                      child: CustomTopBar(
                        title: 'A c c o u n t  I n f o', 
                        isProfilePage: true,
                      ),
                    ),
                  ],
                ),
                const Expanded(
                  child: Center(
                    child: Text('Please log in to view account information.'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: customGold[200],
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('Users')
                  .doc(currentUid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 100),
                      child: CircularProgressIndicator(color: Colors.black),
                    ),
                  );
                }

                final userData = snapshot.data?.data() as Map<String, dynamic>? ?? {};

                // Field Values
                final String fullName = userData['fullName'] ?? userData['name'] ?? 'John Doe';
                final String username = userData['username'] ?? '@johndoe';
                final String email = userData['email'] ?? 'johndoe@example.com';
                final String phone = userData['phone'] ?? '+65 9123 4567';
                final String dob = userData['dob'] ?? '01/01/2000';
                final String gender = userData['gender'] ?? 'Not Specified';
                final String bio = userData['bio'] ?? 'No bio added yet.';
                final String? avatarId = userData['avatarId'];
                final AvatarModel? avatar = findAvatarById(avatarId);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Bar
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
                          onPressed: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            } else {
                              Navigator.pushReplacementNamed(context, '/home');
                            }
                          },
                        ),
                        const Expanded(
                          // UPDATED HERE
                          child: CustomTopBar(
                            title: 'A c c o u n t  I n f o',
                            isProfilePage: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Avatar & Header Display
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              // Direct navigation to AvatarPickerPage
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AvatarPickerPage(),
                                ),
                              );
                            },
                            child: Stack(
                              children: [
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.black, width: 1.5),
                                    color: customGold[400],
                                    image: avatar != null
                                        ? DecorationImage(
                                            image: AssetImage(avatar.imagePath),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: avatar == null
                                      ? const Icon(Icons.person, size: 50, color: Colors.black54)
                                      : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: customGold[500],
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.black, width: 1.5),
                                    ),
                                    child: const Icon(Icons.edit, size: 16, color: Colors.black),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            fullName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            username,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Account Information Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: customGold[300],
                        border: Border.all(color: Colors.black, width: 1.5),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Personal Details",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  if (!_isEditing) {
                                    _populateControllers(userData);
                                  }
                                  setState(() {
                                    _isEditing = !_isEditing;
                                  });
                                },
                                icon: Icon(
                                  _isEditing ? Icons.close : Icons.edit_note,
                                  color: Colors.black,
                                  size: 20,
                                ),
                                label: Text(
                                  _isEditing ? "Cancel" : "Edit",
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(color: Colors.black54, height: 10),
                          const SizedBox(height: 10),

                          if (!_isEditing) ...[
                            _buildInfoRow(Icons.person_outline, "Full Name", fullName),
                            const SizedBox(height: 12),
                            _buildInfoRow(Icons.alternate_email, "Username", username),
                            const SizedBox(height: 12),
                            _buildInfoRow(Icons.email_outlined, "Email", email),
                            const SizedBox(height: 12),
                            _buildInfoRow(Icons.phone_outlined, "Phone", phone),
                            const SizedBox(height: 12),
                            _buildInfoRow(Icons.cake_outlined, "Date of Birth", dob),
                            const SizedBox(height: 12),
                            _buildInfoRow(Icons.wc, "Gender", gender),
                            const SizedBox(height: 12),
                            _buildInfoRow(Icons.info_outline, "Bio", bio),
                          ] else ...[
                            _buildInputField(_nameController, "Full Name", Icons.person_outline),
                            const SizedBox(height: 12),
                            _buildInputField(_usernameController, "Username", Icons.alternate_email),
                            const SizedBox(height: 12),
                            _buildInputField(_emailController, "Email", Icons.email_outlined),
                            const SizedBox(height: 12),
                            _buildInputField(_phoneController, "Phone", Icons.phone_outlined),
                            const SizedBox(height: 12),
                            _buildInputField(_dobController, "Date of Birth", Icons.cake_outlined),
                            const SizedBox(height: 12),
                            _buildInputField(_genderController, "Gender", Icons.wc),
                            const SizedBox(height: 12),
                            _buildInputField(_bioController, "Bio", Icons.info_outline, maxLines: 3),
                            const SizedBox(height: 16),

                            // Save Button
                            SizedBox(
                              width: double.infinity,
                              height: 45,
                              child: ElevatedButton(
                                onPressed: _isSaving ? null : _saveProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: customGold[500],
                                  foregroundColor: Colors.black,
                                  side: const BorderSide(color: Colors.black, width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.black,
                                        ),
                                      )
                                    : const Text(
                                        "Save Changes",
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.black),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black87),
        prefixIcon: Icon(icon, color: Colors.black),
        filled: true,
        fillColor: customGold[200],
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black, width: 2.0),
        ),
      ),
    );
  }
}