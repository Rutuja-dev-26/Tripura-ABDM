import 'package:dio/dio.dart';
import '../../networking/dio_client.dart';

class LoginController extends DioClient {
  Future<Response?> syncConcierge(jsonData) async {
    return await requestPOSTSync(
      path: "/syncAppDataABDM",
      body: jsonData,

    );
  }

  Future<Response?> login(jsonData) async {
    return await requestPOSTBase(
      path: "/login",
      body: jsonData,
    );
  }

  Future<Response?> getUsertype(jsonData) async {
    return await requestGETBase(
      path: "/usertype",
      body: jsonData, token: '',
    );
  }
}
