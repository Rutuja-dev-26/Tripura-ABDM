import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medixcel_abdm/screens/abha/abha_screen.dart';
import 'package:medixcel_abdm/screens/login/LoginScreen.dart';
import 'package:medixcel_abdm/screens/splash/splash_screen.dart';
import 'package:workmanager/workmanager.dart';

import 'Database/Database_helper.dart';
import 'Database/db_tables/db_tables.dart';
import 'constants/Constant.dart';
import 'constants/Theme.dart';
import 'controller/login/login_controller.dart';
import 'l10n/app_localizations.dart';
import 'model/login/sync_responce.dart';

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
            print("⚠️ Unexpected response type: ${response.data.runtimeType}");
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
            print("✅ Record ${e['offlineAppLogData_id']} synced successfully.");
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

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    debugPrint("WorkManager Triggered: $task");

    if (task == "fetchAppointmentsForWidget") {
      debugPrint("📡 Background Task Running: API will be called now...");

      await fetchDataFromServer();
    }

    return Future.value(true);
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: true, // set false for release
  );
  // Periodic task - must be >= 15 minutes
  Workmanager().registerPeriodicTask(
    "background_task",
    "fetchAppointmentsForWidget",
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp(
        title: 'Flutter Demo',
        locale: Locale('en'),
        supportedLocales: const [Locale('en'), Locale('hi'), Locale('bn')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'OpenSans',
          scaffoldBackgroundColor: Colors.white,
          primaryColor: ArgonColors.blueApp,
          indicatorColor: ArgonColors.blueApp,
          radioTheme: RadioThemeData(
            fillColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.selected)) {
                return ArgonColors.blueApp;
              }
              return Colors.grey;
            }),
          ),
          progressIndicatorTheme: ProgressIndicatorThemeData(
            color: ArgonColors.blueApp,
          ),
          inputDecorationTheme: const InputDecorationTheme(),
          colorScheme: ColorScheme.light(primary: ArgonColors.blueApp),
        ),
        home: SplashScreen(),
      ),
    );
  }
}
