import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_abdm/constants/utils.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Constant.dart';
import '../../controller/login/login_controller.dart';
import '../../model/login/sync_responce.dart';

class SyncService {
  static Future<SyncResponce?> syncConcierge({
    /* required String username,
    required String userType,*/
    String? log_type,
    String? log_sub_type,
    double? latitude,
    double? longitude,
    String? request,
    String? response,
    String? mobile,
    String localId = "0",
  }) async {
    final loginController = LoginController();
    String currentDateTime = DateFormat(
      'yyyy-MM-dd HH:mm:ss',
    ).format(DateTime.now());
    // 🔹 Get device info (your earlier function)
    Map<String, dynamic>? deviceInfo = await Utils.getDeviceInfo();
    // 🔹 Extract only 'id' from device info safely
    String deviceId = deviceInfo?["id"]?.toString() ?? "unknown";
    final PackageInfo info = await PackageInfo.fromPlatform();

    String versionId = "";
    String versionName = "";

    try {
      versionId = info.version ?? "";
      versionName = info.buildNumber ?? "";
    } catch (e) {}

    final requestData = {
      "app_logs": [
        {
          "local_id": Constant.userID,
          "userId": Constant.userID,
          "log_type": log_type,
          "log_sub_type": log_sub_type,
          "username": Constant.mobileNo,
          "usertype": Constant.userType,
          "timestamp": currentDateTime,
          "mobile": mobile,
          "location": {
            "latitude": latitude?.toString() ?? "",
            "longitude": longitude?.toString() ?? "",
          },
          "unique_id": "${Constant.userID}_${deviceId ?? 'unknown'}",
          // 🔹 Add device_info object here
          "device_info": deviceInfo ?? {},
          "request": request ?? '',
          "response": response ?? '',
          "version_id": versionId ?? "",
          "version_name": versionName ?? "",
        },
      ],
    };

    print("✅ Request syncConcierge: $requestData");

    if (await Utils.isConnected()) {
      try {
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
            print("Unexpected response type: ${response.data.runtimeType}");
            return null;
          }

          return SyncResponce.fromJson(dataMap);
        } else
        {
          try {
            final safeRequestData = requestData ?? {};
            final data = {
              'request': jsonEncode(safeRequestData),
              'isSync': 0,
              'user_id': Constant.userID,
              'isactive': 1,
              'created_by': Constant.userID.toString(), // TEXT column
              'created_dt': DateTime.now().toIso8601String(),
            };

            final db = await DatabaseHelper.instance.database;
            await db.insert(DbTables.offlineAppLogData, data); // ✅ use correct table name
            print("✅ Offline data inserted successfully.");
          } catch (e) {
            print("❌ Error inserting offline log: $e");
          }
        }
      } catch (e) {
        print("Error parsing response: $e");
      }
    }
    else {

    }
   // else


    return null;
  }
}
