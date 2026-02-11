import 'package:flutter/material.dart';
import 'package:medixcel_abdm/model/login/login_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../widgets/drawer.dart';

class ProfilePage extends StatelessWidget {
  final LoginResponse loginResponse;

  const ProfilePage({Key? key, required this.loginResponse}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final name = loginResponse.data?.name ?? "";
    final userType = loginResponse.data?.userType ?? "";
    final mobile = loginResponse.data?.mobile ?? "";
    final email = loginResponse.data?.email ?? "";

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFF),
        appBar: AppBar(
          backgroundColor: ArgonColors.primary,
          iconTheme: const IconThemeData(color: Colors.white),
          elevation: 0,
          title: Text(
            Constant.profile,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
            ),
          ),
        ),
        drawerEnableOpenDragGesture: false,
        drawer: ArgonDrawer(currentPage: Constant.profile),
        body: Stack(
          children: [
            // Gradient header background
            Container(
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    ArgonColors.primary,
                    ArgonColors.primary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            // Profile content
            SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Profile Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 30),
                    child: Column(
                      children: [
                        // Avatar with ring
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                ArgonColors.primary,
                                ArgonColors.primary.withOpacity(0.7),
                              ],
                            ),
                          ),
                          padding: const EdgeInsets.all(3),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white,
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : '',
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),

                        // Name
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1C3A5F),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          userType,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 25),

                        // Divider
                        const Divider(
                          thickness: 0.6,
                          color: Colors.grey,
                          indent: 20,
                          endIndent: 20,
                        ),

                        const SizedBox(height: 20),

                        // Info Cards Section
                        _buildInfoTile(
                          icon: Icons.phone_android_rounded,
                          title: "Mobile Number",
                          value: mobile,
                        ),
                        const SizedBox(height: 15),
                        _buildInfoTile(
                          icon: Icons.mail_outline_rounded,
                          title: "Email ID",
                          value: email,
                        ),
                        const SizedBox(height: 15),
                        _buildInfoTile(
                          icon: Icons.badge_outlined,
                          title: "User Type",
                          value: userType,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Edit Profile Button
                 /* ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit, color: Colors.white),
                    label: const Text(
                      "Edit Profile",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ArgonColors.primary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 5,
                    ),
                  ),*/
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // === Info Tile Widget ===
  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blueGrey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: ArgonColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: ArgonColors.primary, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isNotEmpty ? value : '-',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF1C3A5F),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
