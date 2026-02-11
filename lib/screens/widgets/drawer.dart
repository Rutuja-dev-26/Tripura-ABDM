/*
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:material_dialogs/widgets/buttons/icon_outline_button.dart';
import 'package:medixcel_abdm/constants/Constant.dart';
import 'package:medixcel_abdm/screens/abha/abha_screen.dart';
import 'package:medixcel_abdm/screens/abha/create_abha.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../constants/Theme.dart';
import '../../model/login/login_response.dart';
import '../about/about_us.dart';
import '../home/home.dart';
import '../login/LoginScreen.dart';
import '../profile/profile.dart';
import '../settings/settings.dart';
import 'drawer-tile.dart';
import 'package:material_dialogs/dialogs.dart';

class ArgonDrawer extends StatefulWidget {
  final String? currentPage;

  const ArgonDrawer({super.key, this.currentPage});

  @override
  State<ArgonDrawer> createState() => _ArgonDrawerState();
}

class _ArgonDrawerState extends State<ArgonDrawer> {
  String _version = "";

  LoginResponse? loginResponse;
  final box = GetStorage();

  @override
  void initState() {
    super.initState();
    _loadVersion();

    var loginres = box.read(Constant.profileResponse);
    setState(() {
      if (loginres != null && loginres != '') {
        loginResponse = LoginResponse.fromJson(json.decode(loginres));
      }
    });
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _version = "V- ${info.version}"; // Example: V- 1.0.2
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: ArgonColors.white,
        child: Column(
          children: [
            // --- Scrollable content above ---
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfilePage(loginResponse: loginResponse!),
                          ),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(8),
                            bottomRight: Radius.circular(8),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12.withOpacity(0.08),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Profile avatar
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.blue.shade50,
                              child: Text(
                                (loginResponse?.data?.name != null &&
                                    loginResponse!.data!.name!.isNotEmpty)
                                    ? loginResponse!.data!.name![0].toUpperCase()
                                    : '',
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // User info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    loginResponse?.data?.name ?? "",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    loginResponse?.data?.userType ?? "",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    loginResponse?.data?.mobile ?? "",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),

                            const Icon(
                              Icons.chevron_right,
                              color: Colors.grey,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    )
,
                    // ===== Drawer Header =====
                    */
/*GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfilePage(
                              loginResponse: loginResponse!,

                            ),
                          ),
                        );                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                        decoration: const BoxDecoration(
                          color:  Colors.white,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(15),
                            bottomRight: Radius.circular(15),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                         *//*
*/
/* gradient: LinearGradient(
                            colors: [
                              Color(0xFF4a90e2),
                              Color(0xFF357ABD),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),*//*
*/
/*
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Profile avatar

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
                                radius: 35,
                                backgroundColor: Colors.white,
                                child: Text(
                                  (loginResponse?.data?.name != null &&
                                      loginResponse!.data!.name!.isNotEmpty)
                                      ? loginResponse!.data!.name![0].toUpperCase()
                                      : '',
                                  style: TextStyle(
                                    color: ArgonColors.primary,
                                    fontSize: 40,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 18),

                            // User info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    loginResponse?.data?.name ?? "",
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.badge, size: 16, color: Colors.white70),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          loginResponse?.data?.userType ?? "",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.phone, size: 16, color: Colors.white70),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          loginResponse?.data?.mobile ?? "",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),*//*



                    //Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                    SizedBox(height: 20),
                    //Expanded(
                    // flex: 2,
                    //child:
                    ListView(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.only(left: 16, right: 16),
                      children: [
                        DrawerTile(
                          icon: Icons.home,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ABHAScreen(
                                  */
/*userType: Constant.userType,*//*

                                ),
                              ),
                            );
                          },
                          iconColor: ArgonColors.primary,
                          title: Constant.home_page,
                          isSelected: widget.currentPage == Constant.home_page
                              ? true
                              : false,
                        ),
                        DrawerTile(
                          icon: Icons.credit_card,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CreateAbha(
                                  */
/*userType: Constant.userType,*//*

                                ),
                              ),
                            );
                          },
                          iconColor: ArgonColors.primary,
                          title: Constant.createabha_page,
                          isSelected: widget.currentPage == Constant.createabha_page
                              ? true
                              : false,
                        ),
                        DrawerTile(
                          icon: Icons.info,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AboutUs(),
                              ),
                            );
                          },
                          iconColor: ArgonColors.primary,
                          title: Constant.about_us,
                          isSelected: widget.currentPage == Constant.about_us
                              ? true
                              : false,
                        ),
                        DrawerTile(
                          icon: Icons.settings,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SettingScreen(),
                              ),
                            );
                          },
                          iconColor: ArgonColors.primary,
                          title: Constant.settings,
                          isSelected: widget.currentPage == Constant.settings
                              ? true
                              : false,
                        ),
                        DrawerTile(
                          icon: Icons.account_circle,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfilePage(loginResponse: loginResponse!),
                              ),
                            );
                          },
                          iconColor: ArgonColors.primary,
                          title: Constant.profile,
                          isSelected: widget.currentPage == Constant.profile
                              ? true
                              : false,
                        ),

                        DrawerTile(
                          icon: Icons.cloud_upload_rounded,
                          onTap: () {
                           */
/* Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfilePage(loginResponse: loginResponse!),
                              ),
                            );*//*

                          },
                          iconColor: ArgonColors.primary,
                          title: Constant.uploadData,
                          isSelected: widget.currentPage == Constant.uploadData
                              ? true
                              : false,
                        ),
                      ],
                    ),
                    //),
                    //Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),

           */
/* //
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 16, right: 16, bottom: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ArgonColors.primary.withOpacity(0.5)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: ArgonColors.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.card_giftcard,
                            color: Color(0xFFF5A623),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              "Reward Points",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "You have 1,250 points",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: ArgonColors.primary.withOpacity(0.8),
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),


            // --- Bottom logout container ---
            Container(
              padding: EdgeInsets.only(left: 15, right: 16, bottom: 16),
              child: Column(
                // crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  Divider(thickness: 0, color: ArgonColors.muted),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              HomeScreen(userType: Constant.userType),
                        ),
                      );
                    },
                    child: Container(
                      // padding: EdgeInsets.only(left: 30, bottom: 10, top: 5),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            height: 60,
                            width: 60,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(40),
                              border: Border.all(
                                  width: 1,
                                  color: ArgonColors.primary.withOpacity(0.8)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/img/tripura_map.png',
                              fit: BoxFit.contain,
                            ),
                          ),

                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 10, bottom: 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          _version.isEmpty ? "Loading..." : _version,

                          style: TextStyle(
                            color: ArgonColors.blueApp,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(width: 10),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AboutUs(),
                              ),
                            );
                          },
                          child: Padding(
                            padding: EdgeInsets.only(left: 50),
                            child: Icon(
                              Icons.info_outline,
                              color: ArgonColors.blueApp,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(thickness: 0, color: ArgonColors.muted),


                  // Logout button
                  GestureDetector(
                    onTap: () {
                      Dialogs.materialDialog(
                        msg: 'Are you sure you want to logout?',
                        title: "Logout",
                        color: Colors.white,
                        context: context,
                        actions: [
                          IconsOutlineButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            text: 'Cancel',
                            iconData: Icons.cancel_outlined,
                            textStyle: const TextStyle(color: Colors.grey),
                            iconColor: Colors.grey,
                          ),
                          IconsOutlineButton(
                            onPressed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (context) => LoginScreen()),
                                    (Route<dynamic> route) => false,
                              );
                            },
                            text: 'Logout',
                            iconData: Icons.logout,
                            color: ArgonColors.orangeApp,
                            textStyle: const TextStyle(color: Colors.white),
                            iconColor: Colors.white,
                          ),
                        ],
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: ArgonColors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ArgonColors.primary.withOpacity(0.6)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.logout, color: Color(0xFFF5A623), size: 20),
                          SizedBox(width: 8),
                          Text(
                            "Logout",
                            style: TextStyle(
                              color: Color(0xFFF5A623),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),*//*



            Padding(
              padding: const EdgeInsets.only(top: 8, left: 0, right: 0, bottom: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 45,
                          width: 45,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF4A90E2),
                                Color(0xFF6BB8FF),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF4A90E2).withOpacity(0.4),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.card_giftcard,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              "Reward Points",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "You have 1,250 points",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF4A90E2),
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),


// --- Bottom Section ---
            Container(
              padding: const EdgeInsets.only(left: 15, right: 16, bottom: 20, top: 10),
              child: Column(
                children: [
                  const Divider(thickness: 0, color: Colors.transparent),

                  // Center logo/map icon
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HomeScreen(userType: Constant.userType),
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        Container(
                          height: 65,
                          width: 65,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.white, Color(0xFFF5F5F5)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(40),
                            border: Border.all(
                              color: ArgonColors.primary.withOpacity(0.4),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/img/tripura_map.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),

                  // Version + About row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _version.isEmpty ? "Loading..." : _version,
                        style: TextStyle(
                          color: ArgonColors.blueApp,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => AboutUs()),
                          );
                        },
                        child: const Icon(
                          Icons.info_outline,
                          color: Color(0xFF007AFF),
                          size: 18,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Premium Logout Button
                  GestureDetector(
                    onTap: () {
                      Dialogs.materialDialog(
                        msg: 'Are you sure you want to logout?',
                        title: "Logout",
                        color: Colors.white,
                        context: context,
                        actions: [
                          IconsOutlineButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            text: 'Cancel',
                            iconData: Icons.cancel_outlined,
                            textStyle: const TextStyle(color: Colors.grey),
                            iconColor: Colors.grey,
                          ),
                          IconsOutlineButton(
                            onPressed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (context) => LoginScreen()),
                                    (Route<dynamic> route) => false,
                              );
                            },
                            text: 'Logout',
                            iconData: Icons.logout,
                            color: const Color(0xFF4A90E2),
                            textStyle: const TextStyle(color: Colors.white),
                            iconColor: Colors.white,
                          ),
                        ],
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF4A90E2),
                            Color(0xFF6BB8FF),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF4A90E2).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            "Logout",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
}
*/
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_abdm/screens/reward/reward.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/widgets/buttons/icon_outline_button.dart';

import '../../constants/Theme.dart';
import '../../constants/Constant.dart';
import '../../model/login/login_response.dart';
import '../home/home.dart';
import '../profile/profile.dart';
import '../login/LoginScreen.dart';
import '../about/about_us.dart';
import '../settings/settings.dart';
import '../abha/create_abha.dart';
import '../abha/abha_screen.dart';
import '../uploaddata/upload_data.dart';
import 'drawer-tile.dart';

class ArgonDrawer extends StatefulWidget {
  final String? currentPage;

  const ArgonDrawer({super.key, this.currentPage});

  @override
  State<ArgonDrawer> createState() => _ArgonDrawerState();
}

class _ArgonDrawerState extends State<ArgonDrawer> {
  String _version = "";
  LoginResponse? loginResponse;
  final box = GetStorage();

  @override
  void initState() {
    super.initState();
    _loadVersion();

    var loginres = box.read(Constant.profileResponse);
    if (loginres != null && loginres != '') {
      loginResponse = LoginResponse.fromJson(json.decode(loginres));
    }
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _version = "V- ${info.version}";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // ===== Header (User info) =====
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFF4A90E2).withOpacity(0.15),
                    child: Text(
                      (loginResponse?.data?.name?.isNotEmpty ?? false)
                          ? loginResponse!.data!.name![0].toUpperCase()
                          : '',
                      style: const TextStyle(
                        color: Color(0xFF4A90E2),
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loginResponse?.data?.name ?? "User Name",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          loginResponse?.data?.userType ?? "User Type",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          loginResponse?.data?.mobile ?? "",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                ],
              ),
            ),

            // ===== Drawer Menu =====
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  DrawerTile(
                    icon: Icons.home_rounded,
                    title: Constant.home_page,
                    iconColor: const Color(0xFF4A90E2),
                    isSelected: widget.currentPage == Constant.home_page,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ABHAScreen()),
                    ),
                  ),
                  DrawerTile(
                    icon: Icons.credit_card_rounded,
                    title: Constant.createabha_page,
                    iconColor: const Color(0xFF4A90E2),
                    isSelected: widget.currentPage == Constant.createabha_page,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CreateAbha()),
                    ),
                  ),
                  DrawerTile(
                    icon: Icons.info_outline_rounded,
                    title: Constant.about_us,
                    iconColor: const Color(0xFF4A90E2),
                    isSelected: widget.currentPage == Constant.about_us,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AboutUs()),
                    ),
                  ),
                  DrawerTile(
                    icon: Icons.settings_rounded,
                    title: Constant.settings,
                    iconColor: const Color(0xFF4A90E2),
                    isSelected: widget.currentPage == Constant.settings,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SettingScreen()),
                    ),
                  ),
                  DrawerTile(
                    icon: Icons.account_circle_rounded,
                    title: Constant.profile,
                    iconColor: const Color(0xFF4A90E2),
                    isSelected: widget.currentPage == Constant.profile,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfilePage(loginResponse: loginResponse!),
                      ),
                    ),
                  ),
                  if (Constant.userType.toLowerCase() == "state volunteer")
                  DrawerTile(
                    icon: Icons.cloud_upload_rounded,
                    title: Constant.uploadData,
                    iconColor: const Color(0xFF4A90E2),
                    isSelected: widget.currentPage == Constant.uploadData,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DataUploadScreen(),
                      ),
                    ),
                  ),

                  // ===== Reward Card =====
                  if (Constant.userType=="State Resource"||Constant.userType=="ASHA")
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: (){
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RewardScreen(),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              height: 45,
                              width: 45,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF4A90E2), Color(0xFF6BB8FF)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.card_giftcard, color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Reward Points",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "You have ${Constant.totalRewardPoints} points",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded,
                                color: Color(0xFF4A90E2), size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ===== Bottom Section =====
            GestureDetector(
              onTap: () {
                /*Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        HomeScreen(userType: Constant.userType),
                  ),
                );*/
              },
              child: Container(
                // padding: EdgeInsets.only(left: 30, bottom: 10, top: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      height: 60,
                      width: 60,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                            width: 1,
                            color: ArgonColors.primary.withOpacity(0.8)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/img/tripura_map.png',
                        fit: BoxFit.contain,
                      ),
                    ),

                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10, bottom: 5, top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    _version.isEmpty ? "Loading..." : _version,

                    style: TextStyle(
                      color: ArgonColors.blueApp,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AboutUs(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.only(left: 50),
                      child: Icon(
                        Icons.info_outline,
                        color: ArgonColors.blueApp,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),



            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 10),
              child: Column(
                children: [
                 /* Text(
                    _version.isEmpty ? "Loading..." : _version,
                    style: const TextStyle(
                      color: Color(0xFF4A90E2),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),*/

                  // Logout button
                  GestureDetector(
                    onTap: () {
                      Dialogs.materialDialog(
                        msg: 'Are you sure you want to logout?',
                        title: "Logout",
                        color: Colors.white,
                        context: context,
                        actions: [
                          IconsOutlineButton(
                            onPressed: () => Navigator.pop(context),
                            text: 'Cancel',
                            iconData: Icons.cancel_outlined,
                            textStyle: const TextStyle(color: Colors.grey),
                            iconColor: Colors.grey,
                          ),
                          IconsOutlineButton(
                            onPressed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (context) => const LoginScreen()),
                                    (route) => false,
                              );
                            },
                            text: 'Logout',
                            iconData: Icons.logout_rounded,
                            color: const Color(0xFF4A90E2),
                            textStyle: const TextStyle(color: Colors.white),
                            iconColor: Colors.white,
                          ),
                        ],
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4A90E2), Color(0xFF6BB8FF)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4A90E2).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            "Logout",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
