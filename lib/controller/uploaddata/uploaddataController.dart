import 'package:dio/dio.dart';
import '../../networking/dio_client.dart';

class Uploaddatacontroller extends DioClient {

  Future<Response?> getASHAWorkerList(String district, {required String searchQuery}) async {
    return await requestGETBase(
      path: "/users?userType=ASHA&status=enabled&district=$district&name=$searchQuery",
      body: '', token: '',
    );
  }
}
