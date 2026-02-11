import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../widgets/drawer.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final box = GetStorage();
  bool _isABHASettingDoneEnabled =
      GetStorage().read("isABHASettingDone") ?? false;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _showOptions(BuildContext context) {
    String? selectedOption = box.read('selectedABHASettings');
    if (selectedOption == null) {
      selectedOption = "None";
    }

    ValueNotifier<String?> selectedOptionNotifier = ValueNotifier<String?>(selectedOption,);

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      "ABHA Settings",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // Options
                  ValueListenableBuilder<String?>(
                    valueListenable: selectedOptionNotifier,
                    builder: (context, selected, _) {
                      return Column(
                        children: [
                          for (var option in [
                            {
                              'icon':
                                  'assets/img/smartphone.png', // Icons.phone_android,
                              'color': ArgonColors.blueApp,
                              'text': "Mobile",
                              'storageKey': 'Mobile',
                            },
                            {
                              'icon':
                                  'assets/img/driving.png', // Icons.credit_card,
                              'color': ArgonColors.green,
                              'text': "Aadhaar",
                              'storageKey': 'Aadhaar',
                            },
                            {
                              'icon': 'assets/img/Linked.png', // Icons.link,
                              'color': Colors.orange,
                              'text': "Both",
                              'storageKey': 'Both',
                            },
                          ])
                            Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ListTile(
                                leading: Image.asset(
                                  option['icon']
                                      as String, // store file path in your option map
                                  width: 24,
                                  height: 24,
                                  color:
                                      option['color']
                                          as Color?, // optional tint
                                ),

                                /*leading: Icon(
                                  option['icon'] as IconData,
                                  color: option['color'] as Color,
                                ),*/
                                title: Text(
                                  option['text'] as String,
                                  style: TextStyle(fontSize: 16),
                                ),
                                trailing: (selected == option['storageKey']
                                    ? Icon(
                                        Icons.check,
                                        color: ArgonColors.green,
                                      )
                                    : null),
                                onTap: () {
                                  selectedOptionNotifier.value =
                                      option['storageKey'] as String?;
                                },
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          fit: FlexFit.loose,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              "Cancel",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Flexible(
                          fit: FlexFit.loose,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (selectedOptionNotifier.value != null) {
                                box.write(
                                  'selectedABHASettings',
                                  selectedOptionNotifier.value,
                                );
                                await updateUserSetting(
                                selectedOptionNotifier.value ?? "", );

                              }
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              "Save",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> updateUserSetting(String selectedABHASettings) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final box = GetStorage();

      String? userId = box.read('userId').toString();

      if (userId == null) {
        print("⚠️ No userId found in storage.");
        return;
      }

      // Check if user already exists
      final existing = await db.query(
        DbTables.userMaster,
        where: 'user_id = ? AND isactive = ?',
        whereArgs: [userId, 1],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        final data = {
          'abha_setting': selectedABHASettings.isNotEmpty
              ? selectedABHASettings
              : "Both",
        };

        await db.update(
          DbTables.userMaster,
          data,
          where: 'user_id = ?',
          whereArgs: [userId],
        );

        print(
          "✅ Updated ABHA setting for user $userId → $selectedABHASettings",
        );
      } else {
        print("⚠️ No active user found with ID $userId");
      }
    } catch (e, stackTrace) {
      print("❌ Error in updateUserSetting: $e");
      print("StackTrace: $stackTrace");
    }
  }



  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          backgroundColor: ArgonColors.primary,
          iconTheme: IconThemeData(color: Colors.white),
          elevation: 2.0,
          title: Text(
            Constant.settings,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
            ),
          ),
        ),
        backgroundColor: Colors.white,
        drawerEnableOpenDragGesture: false,
        drawer: ArgonDrawer(currentPage: Constant.settings),
        body: Column(
          children: [
            Expanded(
              child: Container(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10.0,
                    horizontal: 16.0,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 25,
                        horizontal: 16,
                      ),
                      child: SettingsOption(
                        icon: Icons.settings,
                        title: "ABHA Settings",
                        onTap: () {
                          _showOptions(context);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final IconData trailingIcon;

  const SettingsOption({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingIcon = Icons.arrow_forward_ios,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.black),
          const SizedBox(width: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 18, color: Colors.black54),
          ),
          const Spacer(),
          Icon(trailingIcon, color: Colors.black, size: 22),
        ],
      ),
    );
  }
}
