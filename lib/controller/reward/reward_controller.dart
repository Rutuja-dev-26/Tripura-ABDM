import 'package:dio/dio.dart';
import '../../constants/Constant.dart';
import '../../networking/dio_client.dart';

class RewardController extends DioClient {

  Future<Response?> getReward() async {
    return await requestGETBase(
      path: "/${Constant.userID}/reward",
      body: '', token: '',
    );
  }

  Future<Response?> getRewardSummary() async {
    return await requestGETBase(
      path: "/${Constant.userID}/reward/summary",
      body: '', token: '',
    );
  }
}
