import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../widgets/drawer.dart';

class HomeScreen extends StatefulWidget {
  final String userType;

  const HomeScreen({super.key, required this.userType});
  @override
  State<HomeScreen> createState() => _HomepageState();
}

class _HomepageState extends State<HomeScreen> with TickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     // key: _scaffoldKey,
      drawerEnableOpenDragGesture: false,
      drawer: ArgonDrawer(currentPage: Constant.home_page),
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        //automaticallyImplyLeading: false,
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 2.0,
        title:  Text(Constant.home_page,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18.0.sp,
          ),
        ),
      ),
      body: SafeArea(child:  Center(
        child: Text("Welcome, ${widget.userType}",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ),),
    );
  }
}
