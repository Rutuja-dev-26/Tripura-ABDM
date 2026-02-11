/*import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_abdm/constants/Theme.dart';
import 'dart:async';

import '../../constants/constant.dart';
import '../login/LoginScreen.dart';
import '../widgets/permission_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkAppCall();
  }

  checkAppCall() async {
    // Ensure GetStorage is initialized
    await GetStorage.init();
    Timer(const Duration(seconds: 3), () async {
      final box = GetStorage();
      final bool permissionsGranted = box.read('permissions_granted') ?? false;

      if (permissionsGranted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const PermissionsScreen()),
        );
      }
    });
    print('11');
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(children: [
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
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/img/tripura_map.png',
                  height: 100.sp,
                ),
                SizedBox(height: 12.sp),
                Text(
                  Constant.app_name,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: ArgonColors.black,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.only(bottom: 10.sp),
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
        ]),
      ),
    );
  }
}*/
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medixcel_abdm/screens/widgets/drawer.dart';

import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../login/LoginScreen.dart';
import '../widgets/permission_screen.dart';
import '../widgets/three_image_row.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  checkAppCall() async {
    // Ensure GetStorage is initialized
    await GetStorage.init();
      final box = GetStorage();
      final bool permissionsGranted = box.read('permissions_granted') ?? false;

      if (permissionsGranted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const PermissionsScreen()),
        );
      }
   
    print('11');
  }
  @override
  void initState() {
    super.initState();
    // Set status bar color to white with dark icons
    /*SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark, // for Android
        statusBarBrightness: Brightness.light, // for iOS
      ),
    );*/

    // Animation controller for waves
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    // Navigate after delay
    Timer(const Duration(seconds: 3), () {
      // TODO: Navigate to next screen
      checkAppCall();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white, // Light background
      body: SafeArea(
        child: Stack(
          children: [
            // Center logo and text
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ThreeImageRow(
                    img1: 'assets/img/nha.png',
                    img2: 'assets/img/abdm.jpeg',
                    img3: 'assets/img/mygov.jpg',
                    imageSize: 90,
                    spacing: 8,
                  ),
                  /*Container(
                    height: 130,
                    width: 130,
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
                  const SizedBox(height: 20),
                  Text(
                    Constant.app_name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: ArgonColors.primary, // Dark blue text
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Empowering Digital Health",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700], // Dark grey tagline
                    ),
                  ),
                ],
              ),
            ),
        
            // Animated waves at the bottom
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                height: screenHeight * 0.25,
                width: screenWidth,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: LightWavePainter(_controller.value),
                    );
                  },
                ),
              ),
            ),
        
            // Footer text
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    '©${DateTime.now().year} All Rights Reserved. MediXcel™ is a registered',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'trademark of Plus91 Technologies Pvt Ltd.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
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

// Custom painter for light blue waves
class LightWavePainter extends CustomPainter {
  final double animationValue;

  LightWavePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint wavePaint = Paint()
      //..color = const Color(0xFF4A90E2).withOpacity(0.2)
      ..color = ArgonColors.primary.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    final Path path = Path();

    final double waveHeight = 30;
    final double waveLength = size.width;

    path.moveTo(0, size.height / 2);

    for (double i = 0; i <= waveLength; i++) {
      double y = waveHeight *
          sin((i / waveLength * 2 * pi) + (animationValue * 2 * pi)) +
          size.height / 2;
      path.lineTo(i, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, wavePaint);
  }

  @override
  bool shouldRepaint(covariant LightWavePainter oldDelegate) => true;
}

