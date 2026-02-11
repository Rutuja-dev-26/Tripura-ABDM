import 'dart:async';
import 'package:dio/dio.dart';
import '../../networking/dio_client.dart';


class UpdateAppController extends DioClient {

  Future<Response?> updatedApp(jsonData) async {
    String url = "/appVersionUpdate";
    print("Request URL: $url");
    return await requestPOSTBase(
        path: url,
        body: jsonData
    );
  }
}
