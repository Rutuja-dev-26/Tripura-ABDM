import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_abdm/constants/Theme.dart';
import 'package:medixcel_abdm/model/reward/get_reward_summary.dart';
import '../../constants/Constant.dart';
import '../../constants/utils.dart';
import '../../controller/reward/reward_controller.dart';
import '../../model/reward/get_reward.dart';
import '../widgets/drawer.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  final Color appColor = ArgonColors.primary;

  GetReward? getReward;
  GetRewardSummary? getRewardSummary;

  @override
  void initState() {
    super.initState();
    _loadRewardData();
  }

  Future<void> _loadRewardData() async {
    await _getReward();
    await _getRewardSummary();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ArgonColors.white,
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: Text(
          Constant.myRewards,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18.0,
          ),
        ),
      ),
      drawerEnableOpenDragGesture: false,
      drawer: ArgonDrawer(currentPage: Constant.myRewards),

      body: getReward == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          /// HEADER SECTION
          Container(
            width: double.infinity,
            padding:
            const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  appColor.withOpacity(0.9),
                  const Color(0xFF357ABD),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: appColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  "Rewards Overview",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 20),

                /// MAIN STATS CARD
                Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 18, horizontal: 20),
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      /// REWARD POINTS
                      Column(
                        children: [
                          Icon(Icons.stars_rounded,
                              color: appColor, size: 28),
                          const SizedBox(height: 6),
                          Text(
                            getReward?.data?.rewardPoints?.toString() ??
                                '0',
                            style: TextStyle(
                              color: appColor,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Reward Points",
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      Container(
                        height: 45,
                        width: 1,
                        color: Colors.grey.withOpacity(0.3),
                      ),

                      /// ABHA CREATED
                      Column(
                        children: [
                          Icon(Icons.health_and_safety_rounded,
                              color: Colors.green[600], size: 28),
                          const SizedBox(height: 6),
                          Text(
                            getReward?.data?.totalAbhaCreated
                                ?.toString() ??
                                '0',
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "ABHA Created",
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                const Text(
                  "Keep creating ABHAs and earn more rewards 💎",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// DAILY SUMMARY HEADER
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Icon(Icons.calendar_today, color: appColor, size: 18),
                const SizedBox(width: 8),
                const Text(
                  "Daily Reward Summary",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          /// REWARD SUMMARY LIST
          Expanded(
            child: getRewardSummary?.data == null ||
                getRewardSummary!.data!.isEmpty
                ? const Center(
              child: Text(
                "No reward summary available.",
                style: TextStyle(color: Colors.black54),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: getRewardSummary!.data!.length,
              itemBuilder: (context, index) {
                final DataSummary item =
                getRewardSummary!.data![index];
                String formattedDate = DateFormat("MMM dd, yyyy")
                    .format(DateTime.parse(item.date!));

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: appColor.withOpacity(0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: ListTile(
                    leading: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: appColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child:
                      Icon(Icons.star, color: appColor, size: 20),
                    ),
                    title: Text(
                      formattedDate,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: const Text(
                      "Reward earned on this day",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 10),
                      decoration: BoxDecoration(
                        color: appColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "+${item.rewardPoints}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          /// BOTTOM TIP
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Keep creating ABHA IDs to earn more rewards!",
              style: TextStyle(
                color: appColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 🟢 Fetch total reward details
  Future<void> _getReward() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);
      RewardController controller = RewardController();

      try {
        final response = await controller.getReward();
        if (response != null && response.statusCode == 200) {
          final Map<String, dynamic> decoded = jsonDecode(response.data);
          getReward = GetReward.fromJson(decoded);

          if (getReward?.code == "success") {
            String rewardPoints = (getReward?.data?.rewardPoints != null &&
                getReward!.data!.rewardPoints.toString().isNotEmpty)
                ? getReward!.data!.rewardPoints.toString()
                : "0";

            Constant.totalRewardPoints = rewardPoints;
            setState(() {});
          }
        }
      } catch (e) {
        print(e);
      } finally {
        if (_isLoading) Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  /// 🟣 Fetch reward summary list
  Future<void> _getRewardSummary() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);
      RewardController controller = RewardController();

      try {
        final response = await controller.getRewardSummary();
        if (response != null && response.statusCode == 200) {
          final Map<String, dynamic> decoded = jsonDecode(response.data);
          getRewardSummary = GetRewardSummary.fromJson(decoded);

          if (getRewardSummary?.code == "success" &&
              getRewardSummary?.data != null &&
              getRewardSummary!.data!.isNotEmpty) {
            try {
              getRewardSummary!.data!.sort((a, b) {
                final dateA = DateTime.tryParse(a.date ?? '') ?? DateTime(1900);
                final dateB = DateTime.tryParse(b.date ?? '') ?? DateTime(1900);
                return dateB.compareTo(dateA);
              });
            } catch (e) {
              print("Error sorting reward summary: $e");
            }

            setState(() {
              getRewardSummary;
            });
          }
        }
      } catch (e) {
        print("Reward summary error: $e");
      } finally {
        if (_isLoading) Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

}
