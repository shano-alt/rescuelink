import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../authentication_screen/authentication_screen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  Map<String, dynamic>? userProfile;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    setState(() {
      userProfile = doc.data();
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xfFFFFFF),
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: const Color(0xfFFFFFF),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            headerCard(),

            const SizedBox(height: 16),

            medicalCard(),

            const SizedBox(height: 16),

            contactsCard(),

            const SizedBox(height: 16),

            notificationCard(),

            const SizedBox(height: 16),

            settingsCard(),
          ],
        ),
      ),
    );
  }

  /// PROFILE HEADER
  Widget headerCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xff2E6F9E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [

          Stack(
            children: [

              const CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage(
                    "'https://img.rocket.new/generatedImages/rocket_gen_img_18d43244b-1763297288059.png',"),
              ),

              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            userProfile?['fullname'] ?? "No Name",
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),

          Text(
            userProfile?['email'] ?? "",
            style: const TextStyle(color: Colors.white70),
          ),

          Text(
            userProfile?['phone'] ?? "",
            style: const TextStyle(color: Colors.white),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [

                const Icon(Icons.location_on, color: Colors.white),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    userProfile?['address'] ?? "",
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// MEDICAL INFORMATION
  Widget medicalCard() {

    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [

            const Row(
              children: [
                Icon(Icons.medical_services, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  "Medical Information",
                  style: TextStyle(fontWeight: FontWeight.bold),
                )
              ],
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.bloodtype),
              title: const Text("Blood Type"),
              subtitle: Text(userProfile?['bloodType'] ?? "Unknown"),
            ),

            ListTile(
              leading: const Icon(Icons.health_and_safety),
              title: const Text("Medical Conditions"),
              subtitle:
                  Text(userProfile?['medicalConditions'] ?? "None"),
            ),
          ],
        ),
      ),
    );
  }

  /// EMERGENCY CONTACTS
 Widget contactsCard() {

  List contacts = userProfile?['emergencyContacts'] ?? [];

  return Card(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [

          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              const Row(
                children: [
                  Icon(Icons.contact_phone, color: Colors.orange),
                  SizedBox(width: 8),
                  Text(
                    "Emergency Contacts",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),

              GestureDetector(
                onTap: () {
                  // Add contact page later
                },
                child: const Row(
                  children: [
                    Icon(Icons.add, color: Colors.blue),
                    SizedBox(width: 4),
                    Text(
                      "Add",
                      style: TextStyle(color: Colors.blue),
                    ),
                  ],
                ),
              )
            ],
          ),

          const SizedBox(height: 12),

          /// CONTACT LIST
          Column(
            children: contacts.map<Widget>((contact) {

              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.person, color: Colors.orange),
                ),

                title: Text(contact['name'] ?? ""),

                subtitle: Text(
                  "${contact['relationship'] ?? ""} · ${contact['phone'] ?? ""}",
                ),

                trailing: IconButton(
                  icon: const Icon(Icons.call, color: Colors.green),
                  onPressed: () {
                    // optional: call contact
                  },
                ),
              );

            }).toList(),
          ),
        ],
      ),
    ),
  );
}

  /// NOTIFICATION SETTINGS
  Widget notificationCard() {

    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15)),
      child: const ListTile(
        leading: Icon(Icons.notifications),
        title: Text("Notification Preferences"),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  /// SETTINGS (PRIVACY, HELP, ABOUT, LOGOUT)
  Widget settingsCard() {
  return Card(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      children: [

        ListTile(
          leading: const Icon(Icons.lock, color: Colors.blue),
          title: const Text("Privacy & Security"),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {},
        ),

        const Divider(height: 1),

        ListTile(
          leading: const Icon(Icons.help_outline, color: Colors.orange),
          title: const Text("Help & Support"),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {},
        ),

        const Divider(height: 1),

        ListTile(
          leading: const Icon(Icons.info_outline, color: Colors.green),
          title: const Text("About BantayBayan"),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {},
        ),

        const Divider(height: 1),

        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text("Sign Out"),
          onTap: () async {

            try {

              await FirebaseAuth.instance.signOut();

              if (!mounted) return;

              Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
                '/',
                (route) => false,
              );

            } catch (e) {
              print("Logout error: $e");
            }

          },
        ),

      ],
    ),
  );
}
}