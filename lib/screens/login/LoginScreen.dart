import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_abdm/constants/utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:sqflite/sqflite.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../controller/login/login_controller.dart';
import '../../controller/update_app/updateAppController.dart';
import '../../model/login/login_response.dart';
import '../../model/login/sync_responce.dart';
import '../../model/login/user_type.dart';
import '../../model/update_app/UpdateAppResponse.dart';
import '../abha/abha_screen.dart';
import '../sync/SyncService.dart';
import '../widgets/three_image_row.dart';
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
  TypeData? selectedUserType;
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
  final FocusNode _mobileFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final ScrollController _scrollController = ScrollController();
  UserType userTypeRes = UserType();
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
    if (_formKey.currentState!.validate()) {
      /*setState(() {
      _isLoading = true;
    });*/

      try {
        /*if (showOtpBox) {
        String otp = enteredOtp;
        if (otp == '') {
          setState(() {
            errorMsg = 'Please enter OTP';
          });
        } else if (otp == "123456") {
          setState(() {
            errorMsg = '';
          });
        //  await syncConcierge();

        } else {
          setState(() {
            errorMsg = 'Invalid OTP.';
          });
        }
      } else */
        if (showPasswordField) {
          if (mobileController.text == '') {
            _showError("Enter Mobile No.");
          } else if (passwordController.text == '') {
            _showError("Enter Password.");
          } /* else if (passwordController.text == "password") {
          _goToDashboard();
        }*/ else {
            _loginAPI();
            // _showError("Invalid Password.");
          }
        }
      } finally {
        setState(() {
          //_isLoading = false;
        });
      }
    }
  }

  Future<void> _goToDashboard() async {
    try {
      //Constant.userType = selectedUserType?.text ?? '';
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
          MaterialPageRoute(builder: (context) => ABHAScreen()),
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
        'SELECT COUNT(*) as count FROM ${DbTables.userMaster}',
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
      if (existing.isEmpty) {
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

  Future<void> syncConcierge(
    String log_type,
    String request,
    String response,
  ) async {
    try {
      SyncService.syncConcierge(
            log_type: log_type,
            latitude: latitude,
            longitude: longitude,
            request: request,
            response: response,
          )
          .then((response) {
            if (response != null) {
              print("✅ Sync Success: ${response.toJson()}");
            } else {
              print("❌ Sync Failed");
            }
          })
          .catchError((e) {
            print("Error: $e");
          });
    } catch (e) {
      print(e.toString());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    _mobileFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    /* SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark, // for Android
        statusBarBrightness: Brightness.light, // for iOS
      ),
    );*/
    containerWidth = (40 * pin!.length) + (20 * (pin!.length - 1));
    setState(() {
      _showInitialButtons = false;
      showPasswordField = true;
    });
    // When a field is focused, scroll to it.
    /* _mobileFocus.addListener(() => _scrollToFocused(_mobileFocus));
    _passwordFocus.addListener(() => _scrollToFocused(_passwordFocus));*/

    _initializeAsync();
  }

  Future<void> _initializeAsync() async {
    await getUserLocation();
    await _getUserTypeAPI();
    await fetchDataFromServer();
    await _checkAppVersion();
  }

  Future<void> _checkAppVersion() async {

    final UpdateAppController _updateAppController = UpdateAppController();

    final box = GetStorage();
    String token = (box.read('token') ?? '');
    String deviceType = "";
    if (Platform.isAndroid) {
      deviceType = "android";
    } else if (Platform.isIOS) {
      deviceType = "ios";
    } else {
      deviceType = "unknown";
    }

    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String currentVersion = packageInfo.version;
    String versionCode = packageInfo.buildNumber;

    try {
      final requestData = {
        "platform": deviceType,
        "version": currentVersion,
        "version_code": versionCode,
      };
      print("upadte:$requestData");
      final response = await _updateAppController.updatedApp(requestData);

      if (response != null && response.statusCode == 200) {
        final responseDecoded = jsonDecode(response.data);

        final data = UpdateAppResponse.fromJson(responseDecoded);

        if (data.code == "success" && data.data == true) {
          _showUpdateDialog(context, data.message ?? '');
        } /* else {
          checkAppCall();
        }*/
      } /*else {
        checkAppCall();
      }*/
    } catch (e) {
      print("Error checking app version: $e");
      // checkAppCall();
    }
  }

  void _showUpdateDialog(BuildContext context, String? versionNotes) {
    String staticMessage =
        'We have added new features and fixed some bugs to make your experience seamless.';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // Card Container
              Container(
                margin: const EdgeInsets.only(top: 0),
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "App Update Required",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      versionNotes?.isNotEmpty == true
                          ? versionNotes!
                          : staticMessage,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 45,
                          vertical: 13,
                        ),
                        elevation: 3,
                      ),
                      onPressed: () async {
                        const playStoreUrl =
                            "https://play.google.com/store/apps/details?id=com.plus91.medixcelabdm.medixcel_abdm";
                        const appStoreUrl = "https://apps.apple.com/";

                        final uri = Uri.parse(
                            Platform.isAndroid ? playStoreUrl : appStoreUrl);

                        try {
                          await launchUrl(uri,
                              mode: LaunchMode.externalApplication);
                        } catch (e) {
                          print("Launch error: $e");
                        }
                      },
                      child: const Text(
                        "Update",
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Rocket Image
             /* Positioned(
                top: 0,
                child: Image.asset(
                  'assets/img/rocket.png',
                  height: 50, // ⬅ reduced image size
                  fit: BoxFit.contain,
                ),
              ),*/
            ],
          ),
        ),
      ),
    );

  }

  void _scrollToFocused(FocusNode focusNode) {
    if (focusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!_scrollController.hasClients) return;
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  getUserLocation() async {
    try {
      final position = await Utils.getUserLocation();
      print(
        "📍 User Location => Lat: ${position.latitude}, Lng: ${position.longitude}",
      );

      latitude = position.latitude;
      longitude = position.longitude;
    } catch (e) {
      print("❌ Location Error: $e");
    }
  }

  /*@override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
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
                        padding: const EdgeInsets.only(top: 100, bottom: 30),
                        child: Image.asset(
                          "assets/img/tripura_map.png",
                          height: 100,
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        "Sign In With Password",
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
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: userType,
                      decoration: InputDecoration(
                        labelStyle: const TextStyle(fontSize: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6.0),
                          borderSide: const BorderSide(color: Colors.black),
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
                        style: TextStyle(fontSize: 14, color: Colors.black),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: "ASHA",
                          child: Text(
                            "ASHA Worker",
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                        DropdownMenuItem(
                          value: "STATE_RESOURCE",
                          child: Text(
                            "State Resource",
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                        DropdownMenuItem(
                          value: "STATE_VOLUNTEER",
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
                    SizedBox(height: 15),
                    */ /* if (_showInitialButtons)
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
                      ),*/ /*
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
                              : TextButton.icon(
                            onPressed: _login,
                            icon: const Icon(
                              Icons.login,
                              color: Colors.white,
                              size: 20,
                            ),
                            label: Text(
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
  }*/

  //with resolve scroll
  /* @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            // Background
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/img/connect_bg.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Scrollable form
            SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(24, 0, 24, bottomInset + 100),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 100),
                    Image.asset("assets/img/tripura_map.png", height: 100),
                    const SizedBox(height: 30),
                    const Text(
                      "Sign In With Password",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Mobile
                    TextFormField(
                      controller: mobileController,
                      focusNode: _mobileFocus,
                      decoration: InputDecoration(
                        hintText: "Mobile Number",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 20,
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

                    const SizedBox(height: 15),

                    // Dropdown
                    DropdownButtonFormField<String>(
                      value: userType,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 20,
                        ),
                      ),
                      hint: const Text("Select User Type"),
                      items: const [
                        DropdownMenuItem(
                          value: "ASHA",
                          child: Text("ASHA Worker"),
                        ),
                        DropdownMenuItem(
                          value: "STATE_RESOURCE",
                          child: Text("State Resource"),
                        ),
                        DropdownMenuItem(
                          value: "STATE_VOLUNTEER",
                          child: Text("State Volunteer"),
                        ),
                      ],
                      onChanged: (value) => setState(() => userType = value),
                      validator: (value) =>
                      value == null ? "Please select a user type" : null,
                    ),

                    const SizedBox(height: 20),

                    // Password
                    if (showPasswordField)
                      TextFormField(
                        controller: passwordController,
                        focusNode: _passwordFocus,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          hintText: "Password",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 20,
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
                        validator: (value) =>
                        value == null || value.isEmpty
                            ? "Enter Password"
                            : null,
                      ),

                    const SizedBox(height: 20),

                    // Login button
                    _isLoading
                        ? const CircularProgressIndicator()
                        : TextButton.icon(
                      onPressed: _login,
                      icon: const Icon(Icons.login, color: Colors.white),
                      label: const Text(
                        "Login",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 50,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Footer (only when keyboard closed)
            if (bottomInset == 0)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        '©2025 All Rights Reserved. MediXcel™',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        'Plus91 Technologies Pvt Ltd.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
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
*/

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            // 🌤️ Light background gradient based on primary blue

            /*Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                   // ArgonColors.primary.withOpacity(0.15),
                    //const Color(0xFFEAF4FF),
                    Colors.white,
                    Colors.white,
                    Colors.white,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),*/

            // ✨ Soft blur overlay
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Container(color: Colors.white.withOpacity(0.1)),
            ),

            // 🧾 Scrollable login form
            SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(24, 80, 24, bottomInset + 100),
              child: Column(
                children: [
                  // 🖼️ Logo or header
                  /* Image.asset(
                    "assets/img/tripura_map.png",
                    height: 100,
                  ),*/
                  /*Container(
                    height: 110,
                    width: 110,
                    padding: const EdgeInsets.all(20),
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
                  ),*/
                  ThreeImageRow(
                    img1: 'assets/img/nha.png',
                    img2: 'assets/img/abdm.jpeg',
                    img3: 'assets/img/mygov.jpg',
                    imageSize: 90,
                    spacing: 8,
                  ),
                  const SizedBox(height: 20),

                  // Gradient Text
                  Text(
                    "Sign In With Password",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20, // Slightly larger
                      fontWeight: FontWeight.w700, // Bold
                      color: ArgonColors.black, // Accent color
                      letterSpacing: 0.8, // Subtle spacing
                      height: 1.2, // Line height for elegance
                      shadows: [
                        Shadow(
                          color: Colors.grey.withOpacity(0.3),
                          offset: Offset(2, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  /* Text(
                    "Sign In to Your Account",
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.blueGrey.shade900,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),*/
                  const SizedBox(height: 30),

                  // 🌟 Card container
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: ArgonColors.primary.withOpacity(0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // 📱 Mobile number field
                          TextFormField(
                            controller: mobileController,
                            focusNode: _mobileFocus,
                            decoration: InputDecoration(
                              labelText: "Mobile Number",
                              labelStyle: const TextStyle(
                                fontSize: 14, // 👈 Label text size
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                              prefixIcon: Icon(
                                Icons.phone,
                                color: ArgonColors.primary,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Colors.grey,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: ArgonColors.primary,
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 20,
                              ),
                            ),
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Enter mobile number";
                              } else if (value.length != 10) {
                                return "Enter valid 10-digit number";
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // 👥 User Type Dropdown
                          /*DropdownButtonFormField<String>(
                            value: userType,
                            decoration: InputDecoration(
                              labelText: "Select User Type",
                              labelStyle: const TextStyle(
                                fontSize: 14, // 👈 Label text size
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                              prefixIcon: Icon(Icons.person_outline,
                                  color: ArgonColors.primary),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                BorderSide(color: ArgonColors.primary, width: 2),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 20),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: "ASHA",
                                child: Text("ASHA Worker",  style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),),
                              ),
                              DropdownMenuItem(
                                value: "STATE_RESOURCE",
                                child: Text("State Resource",  style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                )),
                              ),
                              DropdownMenuItem(
                                value: "STATE_VOLUNTEER",
                                child: Text("State Volunteer",  style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                )),
                              ),
                            ],
                            onChanged: (value) =>
                                setState(() => userType = value),
                            validator: (value) =>
                            value == null ? "Select user type" : null,
                          ),*/
                          DropdownButtonFormField<TypeData>(
                            value: selectedUserType,
                            decoration: InputDecoration(
                              labelText: "Select User Type",
                              labelStyle: const TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                              prefixIcon: Icon(
                                Icons.person_outline,
                                color: ArgonColors.primary,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: ArgonColors.primary,
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 20,
                              ),
                            ),

                            // ✅ Safe check for null or empty list
                            items:
                                (userTypeRes.data != null &&
                                    userTypeRes.data!.isNotEmpty)
                                ? (userTypeRes.data as List<TypeData>).map((
                                    TypeData item,
                                  ) {
                                    return DropdownMenuItem<TypeData>(
                                      value: item,
                                      child: Text(
                                        item.text ?? '',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }).toList()
                                : [],

                            onChanged: (value) {
                              setState(() {
                                selectedUserType = value;
                                // If you still want to store string value separately
                                // userType = value?.value;
                              });

                              // 👇 Example usage: print other values
                              debugPrint("Selected ID: ${value?.id}");
                              debugPrint(
                                "Commission: ${value?.commissionAmount}",
                              );
                              debugPrint(
                                "Is Active: ${value?.isCommissionActive}",
                              );
                            },

                            validator: (value) =>
                                value == null ? "Select user type" : null,
                          ),

                          const SizedBox(height: 16),

                          // 🔐 Password Field
                          if (showPasswordField)
                            TextFormField(
                              controller: passwordController,
                              focusNode: _passwordFocus,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: "Password",
                                labelStyle: const TextStyle(
                                  fontSize: 14, // 👈 Label text size
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                                prefixIcon: Icon(
                                  Icons.lock_outline,
                                  color: ArgonColors.primary,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.grey.shade600,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: ArgonColors.primary,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 20,
                                ),
                              ),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? "Enter password"
                                  : null,
                            ),

                          const SizedBox(height: 28),

                          // 🔵 Login Button
                          _isLoading
                              ? CircularProgressIndicator(
                                  color: ArgonColors.primary,
                                )
                              : SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _login,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: ArgonColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 6,
                                    ),
                                    child: const Text(
                                      "Login",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 50),

                  // 📜 Footer
                  if (bottomInset == 0)
                    Column(
                      children: [
                        Text(
                          '©${DateTime.now().year} All Rights Reserved. MediXcel™ is a registered',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blueGrey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'trademark of Plus91 Technologies Pvt Ltd.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blueGrey.shade600,
                            fontWeight: FontWeight.w500,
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
    );
  }

  Future<void> _loginAPI() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      String dataRequestSync = "";
      String dataResponseSync = "";

      Map<String, dynamic> data = {
        "mobile": mobileController.text ?? '',
        "password": passwordController.text ?? '',
        "usertype": selectedUserType?.value ?? '',
        "usertype_id": selectedUserType?.id ?? '',
      };

      dataRequestSync = jsonEncode(data);

      LoginController controller = LoginController();
      try {
        final response = await controller.login(data);

        if (response != null && response.statusCode == 200) {
          final Map<String, dynamic> decoded = jsonDecode(
            response.data,
          ); // ✅ decode here
          LoginResponse loginResponse = LoginResponse.fromJson(decoded);
          //LoginResponse loginResponse = LoginResponse.fromJson(response.data);

          if (loginResponse.code == "success") {
            Utils.showToastMessage(loginResponse.message ?? Constant.tryagain);
            Constant.userID = loginResponse?.data?.userId ?? '';
            Constant.userType = loginResponse?.data?.userType ?? '';
            _isLoading = false;
            Navigator.pop(context);
            final box = GetStorage();
            String loginRes = jsonEncode(loginResponse);
            box.write(Constant.profileResponse, loginRes);

            _goToDashboard();
          } else {
            Utils.showToastMessage(loginResponse.message ?? Constant.tryagain);
          }
        } else {
          if (response != null) {
            final Map<String, dynamic> decoded = jsonDecode(
              response.data,
            ); // ✅ decode here
            LoginResponse loginResponse = LoginResponse.fromJson(decoded);
            Utils.showToastMessage(loginResponse.message ?? Constant.tryagain);
            print(response);
          }
        }
        dataResponseSync = jsonEncode(response?.data ?? {});
      } catch (e) {
        dataResponseSync = e.toString() ?? '';
        Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        if (_isLoading) {
          Navigator.pop(context);
        }
        syncConcierge(
          Constant.log_type_login,
          dataRequestSync,
          dataResponseSync,
        );
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _getUserTypeAPI() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      String dataRequestSync = "";
      String dataResponseSync = "";

      Map<String, dynamic> data = {};

      dataRequestSync = jsonEncode(data);

      LoginController controller = LoginController();
      try {
        final response = await controller.getUsertype(data);

        if (response != null && response.statusCode == 200) {
          final Map<String, dynamic> decoded = jsonDecode(
            response.data,
          ); // ✅ decode here
          userTypeRes = UserType.fromJson(decoded);
          //LoginResponse loginResponse = LoginResponse.fromJson(response.data);

          if (userTypeRes.code == "success") {
            //Utils.showToastMessage(loginResponse.message??Constant.tryagain);
            _isLoading = false;
            Navigator.pop(context);

            setState(() {
              userTypeRes;
            });
          } else {
            //Utils.showToastMessage(loginResponse.message??Constant.tryagain);
          }
        } else {
          /*if (response != null)
          {
            final Map<String, dynamic> decoded = jsonDecode(response.data); // ✅ decode here
            userTypeRes loginResponse = userTypeRes.fromJson(decoded);
            Utils.showToastMessage(loginResponse.message??Constant.tryagain);
            print(response);
          }*/
        }
        dataResponseSync = jsonEncode(response?.data ?? {});
      } catch (e) {
        dataResponseSync = e.toString() ?? '';
        Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        if (_isLoading) {
          Navigator.pop(context);
        }
        //syncConcierge(Constant.log_type_login_usertype, dataRequestSync, dataResponseSync);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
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

  Future<void> fetchDataFromServer() async {
    try {
      final db = await DatabaseHelper.instance.database;

      // 🔍 Fetch unsynced entries
      /* final existing = await db.query(
        DbTables.offlineAppLogData,
        where: 'isSync = ? AND user_id = ? AND isactive = ?',
        whereArgs: [0, Constant.userID, 1],
      );*/

      final existing = await db.rawQuery(
        'SELECT * FROM ${DbTables.offlineAppLogData} WHERE isSync = 0 AND isactive = 1',
      );

      if (existing.isEmpty) {
        print("✅ No unsynced data found.");
        return;
      }

      print("🟡 Found ${existing.length} unsynced entries.");

      final loginController =
          LoginController(); // ensure this works without context

      for (var e in existing) {
        try {
          final d = e['request']?.toString();
          final requestData = jsonDecode(d!);
          final response = await loginController.syncConcierge(requestData);

          print("Raw Response: ${response?.data}");

          if (response != null &&
              response.statusCode == 200 &&
              response.data != null) {
            Map<String, dynamic> dataMap;

            if (response.data is String) {
              dataMap = jsonDecode(response.data);
            } else if (response.data is Map<String, dynamic>) {
              dataMap = response.data;
            } else {
              print(
                "⚠️ Unexpected response type: ${response.data.runtimeType}",
              );
              continue;
            }

            final result = SyncResponce.fromJson(dataMap);
            if (result.code == "success") {
              // ✅ Mark record as synced
              await db.update(
                DbTables.offlineAppLogData,
                {'isSync': 1},
                where: 'offlineAppLogData_id = ?',
                whereArgs: [e['offlineAppLogData_id']],
              );
              print(
                "✅ Record ${e['offlineAppLogData_id']} synced successfully.",
              );
            } else {
              print(
                "❌ Sync failed for record ${e['offlineAppLogData_id']}: ${result.message}",
              );
            }
          } else {
            print(
              "❌ Invalid response from server for record ${e['offlineAppLogData_id']}",
            );
          }

          await Future.delayed(const Duration(seconds: 2)); // small delay
        } catch (err) {
          print("⚠️ Error syncing record ${e['offlineAppLogData_id']}: $err");
        }
      }
    } catch (e) {
      print("🔥 Database or network error: $e");
    }
  }
}
