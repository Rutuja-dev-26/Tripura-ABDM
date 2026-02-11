import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../widgets/drawer.dart';

class AboutUs extends StatefulWidget {
  const AboutUs({super.key});

  @override
  _AboutUsState createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  String _version = "";

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
     // _version = "V- ${info.version} (${info.buildNumber})";
      _version = "V- ${info.version}";
      // Example: V- 1.0.2 (5)
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        drawerEnableOpenDragGesture: false,
        drawer: ArgonDrawer(currentPage: Constant.about_us),
      
        appBar: AppBar(
          backgroundColor: ArgonColors.primary,
          //automaticallyImplyLeading: false,
          iconTheme: IconThemeData(color: Colors.white),
          elevation: 2.0,
          title:  Text(Constant.about_us,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
            ),
          ),
        ),
       /* AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Colors.white,
          centerTitle: true,
          title: Text(
            "About Us",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          leading: Container(
            padding: EdgeInsets.all(2.0),
            margin: EdgeInsets.only(left: 16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4.0,
                  spreadRadius: 1.0,
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },
              iconSize: 20.0,
              color: Colors.black,
            ),
          ),
        ),*/
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              /* const Padding(
                padding: EdgeInsets.only(top: 16.0),
                child: Row(
                  children: [
                    Text('About the app',style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'main' ),),
                  ],
                ),
              ),*/
              /*const SizedBox(height: 10),
              Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset('assets/img/img.png'),
                    ),
                  ),
                ],
              ),*/
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Summary text
                        RichText(
                          text: const TextSpan(
                            text: 'Ayushman Bharat Digital Mission (ABDM)\n\n',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 17,
                              fontFamily: 'main',
                            ),
                            children: <TextSpan>[
                              TextSpan(
                                text:
                                    'The Ayushman Bharat Digital Mission (ABDM) aims to develop the backbone necessary to support the integrated digital health infrastructure of the country. It will bridge the existing gap amongst different stakeholders of Healthcare ecosystem through digital highways.',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
      
                        const SizedBox(height: 20),
      
                        // Title
                        const Text(
                          "The ABDM Ecosystem",
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 17,
                            fontFamily: 'main',
                          ),
                        ),
      
                        const SizedBox(height: 10),
      
                        // Image
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              'assets/img/ABDMEcosystem.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color:
                        Colors.white, // You can add a background color if needed
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(
                          0.2,
                        ), // Shadow color (you can make it darker for more emphasis)
                        blurRadius: 10, // Shadow blur radius
                        offset: const Offset(
                          0,
                          4,
                        ), // Shadow position, adjust to your liking
                      ),
                    ],
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.location_solid,
                          color: ArgonColors.blueApp,
                        ),
                        SizedBox(width: 10),
                        Text(
                          '9th Floor, Tower-I, Jeevan Bharati Building,\n Connaught Place, New Delhi - 110 001',
                          style: TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color:
                        Colors.white, // You can add a background color if needed
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(
                          0.2,
                        ), // Shadow color (you can make it darker for more emphasis)
                        blurRadius: 10, // Shadow blur radius
                        offset: const Offset(
                          0,
                          4,
                        ), // Shadow position, adjust to your liking
                      ),
                    ],
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.phone_fill,
                          color: ArgonColors.blueApp,
                        ),
                        SizedBox(width: 10),
                        Text(
                          '1800-11-4477',
                          style: TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color:
                        Colors.white, // You can add a background color if needed
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(
                          0.2,
                        ), // Shadow color (you can make it darker for more emphasis)
                        blurRadius: 10, // Shadow blur radius
                        offset: const Offset(
                          0,
                          4,
                        ), // Shadow position, adjust to your liking
                      ),
                    ],
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.mail_solid,
                          color: ArgonColors.blueApp,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'abdm@nha.gov.in',
                          style: TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      
              Padding(
                padding: const EdgeInsets.only(top: 16.0, bottom: 16),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color:
                        Colors.white, // You can add a background color if needed
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(
                          0.3,
                        ), // Shadow color (you can make it darker for more emphasis)
                        blurRadius: 10, // Shadow blur radius
                        offset: const Offset(
                          0,
                          4,
                        ), // Shadow position, adjust to your liking
                      ),
                    ],
                  ),
                  child:  Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(Icons.phone_android, color: ArgonColors.blueApp),
                        SizedBox(width: 10),
                        Text(
                          _version.isEmpty ? "Loading..." : _version,
                          style: TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      
              /*
              Padding(
                padding: const EdgeInsets.only(top: 25.0),
                child:  Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white, // You can add a background color if needed
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2), // Shadow color (you can make it darker for more emphasis)
                        blurRadius: 10, // Shadow blur radius
                        offset: const Offset(0, 4), // Shadow position, adjust to your liking
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(9.0), // Increased padding for more spacing around text
                    child: RichText(
                      text: const TextSpan(
                        text: 'About Company\n\n',
                        style: TextStyle(color: Colors.black87, fontSize: 17, fontFamily: 'main'),
                        children: <TextSpan>[
                          */
              /* TextSpan(
                            text: 'You have received a payment\nfrom Aron Finc.\n\n',
                            style: TextStyle(color: Colors.black54, fontSize: 14),
                          ),*/
              /*
                          TextSpan(
                            text: 'Plus91 Technologies Pvt Ltd is a credible Global Digital Healthcare innovator. Plus91 Technologies Pvt Ltd collaborates with local stakeholders to meaningfully improve healthcare delivery systems all over the world.',
                            style: TextStyle(color: Colors.black54, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 18.0, ),
                child:  Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white, // You can add a background color if needed
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2), // Shadow color (you can make it darker for more emphasis)
                        blurRadius: 10, // Shadow blur radius
                        offset: const Offset(0, 4), // Shadow position, adjust to your liking
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(9.0), // Increased padding for more spacing around text
                    child: RichText(
                      text: const TextSpan(
                        text: 'MediXcel\n\n',
                        style: TextStyle(color: Colors.black87, fontSize: 17, fontFamily: 'main'),
                        children: <TextSpan>[
                          TextSpan(
                            text: 'MediXcel Lite caters to the data collection, management and reporting needs within resource constrained environments.',
                            style: TextStyle(color: Colors.black54, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),*/
            ],
          ),
        ),
      ),
    );
  }
}
