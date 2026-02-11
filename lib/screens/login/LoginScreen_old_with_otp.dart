import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_abdm/constants/utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:sqflite/sqflite.dart';

import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../controller/login/login_controller.dart';
import '../../model/login/sync_responce.dart';
import '../abha/abha_screen.dart';
import '../sync/SyncService.dart';
import '../widgets/toast_message.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String? userType;
  bool _isLoading = false;
  bool showOtpBox = false;
  bool showPasswordField = false;
  bool _obscurePassword = true;
  bool _isOtpMode = false;
  String enteredOtp = '';
  String errorMsg = '';
  int _start = 60;
  Timer? _timer;
  double containerWidth = 0.0;
  String? pin = "";
  bool _showInitialButtons = true;
  double? latitude;
  double? longitude;
  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _startTimer() {
    setState(() {
      _start = 60;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_start == 0) {
        timer.cancel();
        setState(() {});
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  void _validateAndProceed(String mode) {
    if (_formKey.currentState!.validate()) {
      if (mode == "otp") {
        setState(() {
          _isOtpMode = true;
          showOtpBox = true;
          showPasswordField = false;
        });
        _startTimer();
      } else if (mode == "password") {
        setState(() {
          showOtpBox = false;
          showPasswordField = true;
        });
      }
    }
  }

  void _resendOtp() {
    _startTimer();
  }

  void _login() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (showOtpBox) {
        String otp = enteredOtp;
        if (otp == '') {
          setState(() {
            errorMsg = 'Please enter OTP';
          });
        } else if (otp == "123456") {
          setState(() {
            errorMsg = '';
          });
          await syncConcierge();
          _goToDashboard();
        } else {
          setState(() {
            errorMsg = 'Invalid OTP.';
          });
        }
      } else if (showPasswordField) {
        if (passwordController.text == '') {
          _showError("Enter Password.");
        } else if (passwordController.text == "password") {
          _goToDashboard();
        } else {
          _showError("Invalid Password.");
        }
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _goToDashboard() async {
    try {
      Constant.userType = userType ?? '';
      Constant.mobileNo = mobileController.text;

      // Update user (ensure it exists in DB)
      await updateUser(mobileController.text);

      final box = GetStorage();
      final db = await DatabaseHelper.instance.database;

      final existing = await db.query(
        DbTables.userMaster,
        where: 'mobile_number = ?',
        whereArgs: [mobileController.text],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        final userId = existing.first['user_id'];
        final abhaSettings = existing.first['abha_setting'];

        box.write('selectedABHASettings', abhaSettings);
        box.write('userId', userId);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ABHAScreen(),
          ),
        );
      }
    } catch (e, stack) {
      print("❌ Error in _goToDashboard: $e");
      print(stack);
    }
  }

  Future<void> updateUser(String mobile) async {
    try {
      final db = await DatabaseHelper.instance.database;

      // Check if user already exists
      final existing = await db.query(
        DbTables.userMaster,
        where: 'mobile_number = ?',
        whereArgs: [mobile],
        limit: 1,
      );

      // Get total row count
      final result = await db.rawQuery(
          'SELECT COUNT(*) as count FROM ${DbTables.userMaster}'
      );
      int totalCount = Sqflite.firstIntValue(result) ?? 0;
      print("📊 Total rows: $totalCount");

      /* if (existing.isNotEmpty) {
        // ✅ Update
        final userId = existing.first['user_id'];
        final abhaSettings = existing.first['abha_setting'];

        final data = {
          'mobile_number': mobile,
          'abha_setting': abhaSettings ?? "Both",
          'isactive': 1,
          'created_by': userId,
          'created_dt': DateTime.now().toIso8601String(),
        };

        await db.update(
          DbTables.userMaster,
          data,
          where: 'user_id = ?',
          whereArgs: [userId],
        );
        print("🔄 Updated user with mobile $mobile");
      } else */
      if(existing.isEmpty){
        // ✅ Insert
        final data = {
          'mobile_number': mobile,
          'abha_setting': "Both",
          'isactive': 1,
          'created_by': (totalCount + 1).toString(),
          'created_dt': DateTime.now().toIso8601String(),
        };

        await db.insert(DbTables.userMaster, data);
        print("➕ Inserted new user with mobile $mobile");
      }
    } catch (e, stackTrace) {
      print("❌ Error in updateUser($mobile): $e");
      print("StackTrace: $stackTrace");
    }
  }






  Future<void> syncConcierge() async {
    try {
      SyncService.syncConcierge(
          log_type: Constant.log_type_login,
          latitude: latitude,
          longitude: longitude,
      ).then((response) {
        if (response != null) {
          print("✅ Sync Success: ${response.toJson()}");
        } else {
          print("❌ Sync Failed");
        }
      }).catchError((e) {
        print("Error: $e");
      });
    }
    catch(e){
      print(e.toString());
    }

  }


  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    containerWidth = (40 * pin!.length) + (20 * (pin!.length - 1));
    getUserLocation();
  }

  getUserLocation() async {
    try {
      final position = await Utils.getUserLocation();
      print("📍 User Location => Lat: ${position.latitude}, Lng: ${position.longitude}");

      latitude = position.latitude;
      longitude = position.longitude;
    } catch (e) {
      print("❌ Location Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Opacity(
              opacity: 0.2,
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/img/connect_bg.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 150, bottom: 30),
                        child: Image.asset(
                          "assets/img/tripura_map.png",
                          height: 100,
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        "Sign in with Password And OTP",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: mobileController,
                      decoration: InputDecoration(
                        hintText: "Mobile Number",
                        hintStyle: TextStyle(fontSize: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 10.0,
                          horizontal: 20.0,
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Mobile number is required";
                        } else if (value.length != 10) {
                          return "Enter valid 10-digit mobile number";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: userType,
                      decoration: InputDecoration(
                        labelStyle: const TextStyle(fontSize: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6.0),
                          borderSide: const BorderSide(
                            color: Colors.blue,
                            width: 2.0,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10.0,
                          horizontal: 20.0,
                        ),
                      ),
                      style: const TextStyle(fontSize: 14, color: Colors.black),
                      hint: const Text(
                        "Select User Type",
                        style: TextStyle(fontSize: 14),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: "ASHA Worker",
                          child: Text(
                            "ASHA Worker",
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                        DropdownMenuItem(
                          value: "State Resource",
                          child: Text(
                            "State Resource",
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                        DropdownMenuItem(
                          value: "State Volunteer",
                          child: Text(
                            "State Volunteer",
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(() => userType = value),
                      validator: (value) =>
                          value == null ? "Please select a user type" : null,
                    ),
                    SizedBox(height: 25),
                    if (_showInitialButtons)
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!_isOtpMode)
                              SizedBox(
                                width: 200,
                                child: TextButton.icon(
                                  onPressed: () => _validateAndProceed("otp"),
                                  icon: const Icon(
                                    Icons.sms,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  label: const Text(
                                    "Login with OTP",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12.0,
                                    ),
                                    backgroundColor: ArgonColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                  ),
                                ),
                              ),
                            if (!_isOtpMode || (_isOtpMode && _start == 0))
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 8.0,
                                  bottom: 8.0,
                                ),
                                child: SizedBox(
                                  width: 200,
                                  child: TextButton.icon(
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        setState(() {
                                          _showInitialButtons = false;
                                          showPasswordField = true;
                                        });
                                        _validateAndProceed("password");
                                      }
                                    },

                                    icon: const Icon(
                                      Icons.lock,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    label: const Text(
                                      "Login with Password",
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12.0,
                                      ),
                                      backgroundColor: ArgonColors.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (showOtpBox)
                      Column(
                        children: [
                          SizedBox(height: 15),
                          Center(
                            child: Container(
                              alignment: Alignment.center,
                              width: 300,
                              child: PinCodeTextField(
                                appContext: context,
                                length: 6,
                                onChanged: (value) {
                                  enteredOtp = value;
                                },
                                pinTheme: PinTheme(
                                  shape: PinCodeFieldShape.box,
                                  borderRadius: BorderRadius.circular(8),
                                  fieldHeight: 40.h,
                                  fieldWidth: 40.w,
                                  activeFillColor: Colors.white,
                                  inactiveFillColor: Colors.white,
                                  selectedFillColor: Colors.white,
                                  activeColor: ArgonColors.blueApp,
                                  selectedColor: ArgonColors.blueApp,
                                  inactiveColor: Colors.grey,
                                ),
                                keyboardType: TextInputType.number,
                                cursorColor: ArgonColors.blueApp,
                              ),
                            ),
                          ),
                          if (errorMsg.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                errorMsg,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          _isLoading
                              ? Center(
                            child: CircularProgressIndicator(
                              color: ArgonColors.primary,
                            ),
                          )
                              : TextButton(
                            onPressed: _login,
                            child: Text(
                              "Login",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                horizontal: 50.0,
                                vertical: 10.0,
                              ),
                              backgroundColor: ArgonColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                          ),

                          SizedBox(height: 15),
                          if (_start > 0)
                            Text(
                              " Resend OTP in 00:${_start.toString().padLeft(2, '0')}",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          else
                            TextButton(
                              onPressed: _resendOtp,
                              child: Text(
                                "Resend OTP",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),

                    // Password field section
                    if (showPasswordField)
                      Column(
                        children: [
                          TextFormField(
                            controller: passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              hintText: "Password",
                              hintStyle: TextStyle(fontSize: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6.0),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 10.0,
                                horizontal: 20.0,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Enter Password";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          _isLoading
                              ? Center(
                                  child: CircularProgressIndicator(
                                    color: ArgonColors.primary,
                                  ),
                                )
                              : TextButton(
                                  onPressed: _login,
                                  child: Text(
                                    "Login",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 50.0,
                                      vertical: 10.0,
                                    ),
                                    backgroundColor: ArgonColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                  ),
                                ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            // Footer
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '©${DateTime.now().year} All Rights Reserved. MediXcel™ is a registered',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        'trademark of Plus91 Technologies Pvt Ltd.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showBeautifulDialog(
    BuildContext context, {
    required String title,
    required String message,
    String okText = 'OK',
    VoidCallback? onOk,
  }) {
    showGeneralDialog(
      context: context,
      barrierLabel: "Dialog",
      barrierDismissible: true,
      barrierColor: Colors.black54,
      transitionDuration: Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        // The actual widget is built in transitionBuilder; return empty here.
        return SizedBox.shrink();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
        );
        return Opacity(
          opacity: animation.value,
          child: Transform.scale(
            scale: curved.value,
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 28.0),
                  padding: EdgeInsets.only(
                    top: 18,
                    left: 18,
                    right: 18,
                    bottom: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 18,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon badge
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_circle_outline,
                            size: 48,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        SizedBox(height: 12),
                        // Title
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8),
                        // Message
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            //color: Theme.of(context).textTheme.bodyText2?.color?.withOpacity(0.8),
                          ),
                        ),
                        SizedBox(height: 18),
                        // OK button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                              if (onOk != null) onOk();
                            },
                            child: Text(
                              okText,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
