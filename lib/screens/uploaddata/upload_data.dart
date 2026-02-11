import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:medixcel_abdm/controller/uploaddata/uploaddataController.dart';
import 'package:medixcel_abdm/model/uploaddata/ASHAWorkerResponse.dart';
import 'package:http/http.dart' as http;

import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../widgets/drawer.dart';

class DataUploadScreen extends StatefulWidget {
  const DataUploadScreen({Key? key}) : super(key: key);

  @override
  State<DataUploadScreen> createState() => _DataUploadScreenState();
}

class _DataUploadScreenState extends State<DataUploadScreen> {
  String? selectedDistrict;
  AshaWorkerData? selectedAshaWorker;
  String? selectedFilePath;
  DateTime? selectedDate;

  double uploadProgress = 0.0;
  int currentProcessed = 0;
  int totalRecords = 0;
  bool isUploadingCsv = true;
  final TextEditingController abhaCountController = TextEditingController();

  void Function(void Function())? dialogSetState;

  List<String> districts = [
    "Dhalai",
    "North Tripura",
    "Unakoti",
    "West Tripura",
    "Khowai",
    "Gomati",
    "Sepahijala",
    "South Tripura",
  ];


  /*Map<String, List<String>> ashaWorkersByDistrict = {
    "West Tripura": ["Asha Devi", "Suman Roy", "Rita Paul"],
    "South Tripura": ["Minati Das", "Anita Dey", "Bina Deb"],
    "North Tripura": ["Nirmala Reang", "Sita Debbarma"],
    "Dhalai": ["Purnima Das", "Rupa Debbarma"],
  };*/

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2022),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx','csv'],
    );

    if (result != null) {
      setState(() {
        selectedFilePath = result.files.single.path!;
      });
    }
  }

  /*Future<void> _getASHAWorker() async {
    if (await Utils.isConnected()) {
      bool _isLoading = true;
      Utils.onLoading(context);

      Uploaddatacontroller controller = Uploaddatacontroller();
      try {
        final response = await controller.getASHAWorkerList(selectedDistrict!);

        if (response != null && response.statusCode == 200) {
          final Map<String, dynamic> decoded = jsonDecode(
            response.data,
          ); // ✅ decode here
          AshaWorkerResponse ashaResponse = AshaWorkerResponse.fromJson(
            decoded,
          );

          if (ashaResponse.code == "success") {
            List<String> ashaNames = (ashaResponse.data)!
                .map((e) => e.name.toString())
                .toList();

            ashaWorkersByDistrict[selectedDistrict!] = [];
            ashaWorkersByDistrict[selectedDistrict!] = ashaNames;

            setState(() {
              ashaWorkersByDistrict;
            });
          }
        }
      } catch (e) {
        print(e);
      } finally {
        if (_isLoading) {
          Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }
*/



  Future<List<dynamic>?> uploadCsv(File csvFile) async {
    try {
      var request = http.MultipartRequest(
        "POST",
        Uri.parse("https://tripura-abdm.medixcel.in/api.php"),
      );

      request.fields["is_initial_call"] = "1";
      request.fields["userId"] = Constant.userID;
      request.fields["ashaId"] = selectedAshaWorker?.userId??'';
      request.fields["flag"] = "process_activities_batch";

      request.files.add(
        await http.MultipartFile.fromPath("activity_file", csvFile.path),
      );

      var streamedResponse = await request.send();
      var responseString = await streamedResponse.stream.bytesToString();
      var response = jsonDecode(responseString);

      if (response["code"] == "success") {
        return response["validated_data"];
      }
      else {
        Utils.showToastMessage(response["message"]);
       // "message" -> "File validated. Ready to process records."
      }
    } catch (e) {
      print(e);
    }
    return null;
  }

  Widget uploadProgressDialog() {
    return StatefulBuilder(
      builder: (context, setState) {
        dialogSetState = setState;

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            isUploadingCsv ? "Uploading CSV..." : "Processing Records",
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 250,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isUploadingCsv) ...[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  const Text("Please wait..."),
                ] else ...[
                  LinearProgressIndicator(value: uploadProgress),
                  const SizedBox(height: 10),
                  Text(
                    "${(uploadProgress * 100).toStringAsFixed(1)}% Completed",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text("$currentProcessed / $totalRecords Records"),
                  const SizedBox(height: 10),
                  AnimatedRotation(
                    turns: uploadProgress * 5,
                    duration: const Duration(milliseconds: 3000),
                    child: const Icon(Icons.sync, size: 30),
                  ),
                ]
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> processRecords(List<dynamic> records) async {
    totalRecords = records.length;

    for (int i = 0; i < records.length; i++) {
      await processSingleRecord(records[i], i + 1);

      currentProcessed = i + 1;
      uploadProgress = currentProcessed / totalRecords;

      if (dialogSetState != null) {
        dialogSetState!(() {});
      }

      setState(() {});

      await Future.delayed(const Duration(milliseconds: 100));
    }
  }



  Future<void> processSingleRecord(dynamic record, int currentLine) async {
    try {
      var request = http.MultipartRequest(
        "POST",
        Uri.parse("https://tripura-abdm.medixcel.in/api.php"),
      );

      request.fields["record_data"] = jsonEncode(record);
      request.fields["uploader_id"] = Constant.userID;
      request.fields["ashaId"] = selectedAshaWorker?.userId??'';
      request.fields["current_line"] = currentLine.toString();
      request.fields["flag"] = "process_single_activity";

      var streamedResponse = await request.send();
      var responseString = await streamedResponse.stream.bytesToString();

        final Map<String, dynamic> decoded = jsonDecode(responseString);

        if (decoded['code'] == 'success') {
          // ✅ Success toast
        } else {
          Utils.showToastMessage(decoded['message'] ?? "");
        }
      print(responseString);
    } catch (e) {
      print(e);
    }
  }

  void _uploadData() async {

    if (await Utils.isConnected()) {
      if (selectedDate == null ||
          selectedDistrict == null ||
          selectedAshaWorker == null ||
          selectedFilePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please fill all fields before uploading"),
          ),
        );
        return;
      }
      // if (selectedFilePath == null) return;

      setState(() {
        uploadProgress = 0.0;
        currentProcessed = 0;
        isUploadingCsv = true;
      });

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => uploadProgressDialog(),
      );

      // 1️⃣ Upload CSV
      var validatedData = await uploadCsv(File(selectedFilePath!));

      if (validatedData == null) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Upload failed!")));
        return;
      }

      // 2️⃣ Switch UI mode
      isUploadingCsv = false;
      dialogSetState!(() {});

      // 3️⃣ Process validated data
      await processRecords(validatedData);

      // 4️⃣ Close dialog
      Navigator.pop(context);

      // 5️⃣ Show completion
      showDialog(
        context: context,
        builder: (context) =>
            AlertDialog(
              title: const Text(
                "Upload Complete!",
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              content: Text(
                "File processed for ${selectedAshaWorker?.name ??
                    ''} on ${DateFormat('dd-MM-yyyy').format(selectedDate!)}",
                style: const TextStyle(fontSize: 12),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      selectedDate = null;
                      selectedDistrict = null;
                      selectedAshaWorker = null;
                      selectedFilePath = null;
                    });
                  },
                  child: const Text("OK", style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
      );
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }

  }


      /*Future<void> saveData() async {

        if (selectedDate == null ||
            selectedDistrict == null ||
            selectedAshaWorker == null ||
            abhaCountController.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Please fill all fields before uploading"),
            ),
          );
          return;
        }

        if (await Utils.isConnected()) {
        try {
          Utils.onLoading(context);
          var request = http.MultipartRequest(
            'POST',
            Uri.parse("https://tripura-abdm.medixcel.in/api.php"),
          );

          // ✅ Add fields (same as FormData.fromMap)
          request.fields["uploader_id"] = Constant.userID;
          request.fields["is_initial_call"] = "1";
          request.fields["userId"] = selectedAshaWorker?.userId??''; // ASHA ID
          request.fields["added_by"] = Constant.userID;
          request.fields["date"] = selectedDate != null
              ? DateFormat('yyyy-MM-dd').format(selectedDate!)
              : '';
          request.fields["district"] = selectedDistrict??'';
          request.fields["abha_created"] = abhaCountController.text??'';
          request.fields["flag"] = "manual_abha_creation_logs";


      var streamedResponse = await request.send();
      var responseString = await streamedResponse.stream.bytesToString();

          // 🧩 Fix concatenated JSON responses like {...}{...}
          if (responseString.contains('}{')) {
            responseString = responseString.replaceAll('}{', '},{');
            responseString = '[$responseString]'; // convert to valid JSON array
          }
          var decodedJson = jsonDecode(responseString);

          AppLogResponse response = AppLogResponse.fromJson(decodedJson);

          if (response.code == "success") {
        showDialog(
          context: context,
          builder: (context) =>
              AlertDialog(
                title: const Text(
                  "Data saved successfully",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {
                        selectedDate = null;
                        selectedDistrict = null;
                        selectedAshaWorker = null;
                        selectedFilePath = null;
                      });
                    },
                    child: const Text("OK", style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
        );
      }
      *//*else {*//*
        Utils.showToastMessage(response.message??'Please try again');
        // "message" -> "File validated. Ready to process records."
     // }
    } catch (e) {
      print(e);
    }
    finally{
      Navigator.pop(context);
    }
      } else {
  Utils.showToastMessage(Constant.internetConMsg);
  }
  }*/
  Future<void> saveData() async {
    if (selectedDate == null ||
        selectedDistrict == null ||
        selectedAshaWorker == null ||
        abhaCountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields before uploading"),
        ),
      );
      return;
    }

    if (await Utils.isConnected()) {
      bool loading = true;
      try {

        Utils.onLoading(context);

        var request = http.MultipartRequest(
          'POST',
          Uri.parse("https://tripura-abdm.medixcel.in/api.php"),
        );

        // ✅ Add form fields
        request.fields["uploader_id"] = Constant.userID;
        request.fields["is_initial_call"] = "1";
        request.fields["userId"] = selectedAshaWorker?.userId ?? '';
        request.fields["added_by"] = Constant.userID;
        request.fields["date"] = selectedDate != null
            ? DateFormat('yyyy-MM-dd').format(selectedDate!)
            : '';
        request.fields["district"] = selectedDistrict ?? '';
        request.fields["abha_created"] = abhaCountController.text;
        request.fields["flag"] = "manual_abha_creation_logs";

        var streamedResponse = await request.send();
        var responseString = await streamedResponse.stream.bytesToString();

        // 🧩 Handle concatenated JSON responses like {...}{...}
        if (responseString.contains('}{')) {
          responseString = responseString.replaceAll('}{', '},{');
          responseString = '[$responseString]'; // make it a valid JSON array
        }

        final decodedJson = jsonDecode(responseString);

        // ✅ Handle both single and multiple responses
        List<AppLogResponse> responses = [];
        if (decodedJson is List) {
          responses = decodedJson.map((e) => AppLogResponse.fromJson(e)).toList();
        } else if (decodedJson is Map<String, dynamic>) {
          responses = [AppLogResponse.fromJson(decodedJson)];
        }

        // ✅ Check success
        bool isSuccess =
        responses.any((res) => res.code?.toLowerCase() == "success");

        if (isSuccess) {
          loading = false;
          Navigator.pop(context); // remove loader

          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text(
                "Data saved successfully",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    setState(() {
                      selectedDate = null;
                      selectedDistrict = null;
                      selectedAshaWorker = null;
                      selectedFilePath = null;
                      abhaCountController.clear();
                    });
                  },
                  child: const Text("OK", style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          );
        } else {
         // Navigator.pop(context); // remove loader
          Utils.showToastMessage(responses.first.message ?? "Please try again");
        }
      } catch (e) {
        //Navigator.pop(context); // remove loader if error
        print("Error saving data: $e");
        Utils.showToastMessage("Something went wrong");
      }
      finally{
        if(loading){
          Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

/*

  void _openAshaSearchDialog() {
    if (selectedDistrict == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select district first")),
      );
      return;
    }

    final allWorkers = ashaWorkersByDistrict[selectedDistrict] ?? [];
    List<String> filteredWorkers = List.from(allWorkers);
    TextEditingController searchCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text(
              "Select ASHA Worker",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: searchCtrl,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: "Search...",
                    hintStyle: const TextStyle(fontSize: 12),
                    prefixIcon: const Icon(Icons.search, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 8,
                    ),
                  ),
                  onChanged: (query) {
                    setStateDialog(() {
                      filteredWorkers = allWorkers
                          .where(
                            (w) =>
                                w.toLowerCase().contains(query.toLowerCase()),
                          )
                          .toList();
                    });
                  },
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 180,
                  width: double.maxFinite,
                  child: filteredWorkers.isEmpty
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.info_outline,
                              color: Colors.grey,
                              size: 32,
                            ),
                            SizedBox(height: 8),
                            Text(
                              "No ASHA workers found",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          itemCount: filteredWorkers.length,
                          itemBuilder: (context, index) {
                            final worker = filteredWorkers[index];
                            return ListTile(
                              dense: true,
                              visualDensity: const VisualDensity(vertical: -2),
                              title: Text(
                                worker,
                                style: const TextStyle(fontSize: 12),
                              ),
                              leading: const Icon(
                                Icons.person_outline,
                                size: 18,
                              ),
                              onTap: () {
                                setState(() {
                                  selectedAshaWorker = worker;
                                });
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
*/


  void _openAshaSearchDialog() {
    if (selectedDistrict == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select district first")),
      );
      return;
    }

    List<AshaWorkerData> filteredWorkers = [];
    TextEditingController searchCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          Future<void> _searchAshaWorker(String query) async {
            if (await Utils.isConnected()) {
            if (query.isEmpty) {
              setStateDialog(() {
                filteredWorkers = [];
              });
              return;
            }

            // ✅ Call API to get filtered ASHA workers
            try {
              Uploaddatacontroller controller = Uploaddatacontroller();
              final response = await controller.getASHAWorkerList(selectedDistrict!, searchQuery: query);

              if (response != null && response.statusCode == 200) {
                final Map<String, dynamic> decoded = jsonDecode(response.data);
                AshaWorkerResponse ashaResponse = AshaWorkerResponse.fromJson(decoded);

                if (ashaResponse.code == "success" && ashaResponse.data != null) {
                  setStateDialog(() {
                    filteredWorkers = ashaResponse.data??[];
                  });
                } else {
                  setStateDialog(() {
                    filteredWorkers = [];
                  });
                }
              }
            } catch (e) {
              print("Error searching ASHA workers: $e");
            }

          } else {
          Utils.showToastMessage(Constant.internetConMsg);
          }
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text(
              "Select ASHA Worker",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: searchCtrl,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: "Search...",
                    hintStyle: const TextStyle(fontSize: 12),
                    prefixIcon: const Icon(Icons.search, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 8,
                    ),
                  ),
                  onChanged: (query) async {
                    await _searchAshaWorker(query); // 👈 Call API on text change
                  },
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 180,
                  width: double.maxFinite,
                  child: filteredWorkers.isEmpty
                      ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.info_outline,
                        color: Colors.grey,
                        size: 32,
                      ),
                      SizedBox(height: 8),
                      Text(
                        "No ASHA workers found",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  )
                      : ListView.builder(
                    itemCount: filteredWorkers.length,
                    itemBuilder: (context, index) {
                      final worker = filteredWorkers[index];
                      return ListTile(
                        dense: true,
                        visualDensity:
                        const VisualDensity(vertical: -2),
                        title: Text(
                          worker.name != null && worker.name!.isNotEmpty
                              ? worker.location != null && worker.location!.isNotEmpty
                              ? "${worker.name} (${worker.location})"
                              : worker.name!
                              : "",
                          style: const TextStyle(fontSize: 12),
                        ),
                        leading: const Icon(
                          Icons.person_outline,
                          size: 18,
                        ),
                        onTap: () {
                          setState(() {
                            selectedAshaWorker = worker;
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blue = const Color(0xFF4A90E2);

    return Scaffold(
      backgroundColor: ArgonColors.white,
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: Text(
          Constant.uploadData,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18.0,
          ),
        ),
      ),
      drawerEnableOpenDragGesture: false,
      drawer: ArgonDrawer(currentPage: Constant.uploadData),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(
              "Select Date",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: blue,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      selectedDate != null
                          ? DateFormat('dd-MM-yyyy').format(selectedDate!)
                          : "Select a date",
                      style: const TextStyle(fontSize: 12),
                    ),
                    const Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            Text(
              "Select District",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: blue,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              hint: const Text(
                "Select District",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black,
                ), // 👈 Black hint text
              ),
              value: selectedDistrict,
              items: districts
                  .map(
                    (d) => DropdownMenuItem<String>(
                      value: d,
                      child: Text(d, style: const TextStyle(fontSize: 12)),
                    ),
                  )
                  .toList(),
              onChanged: (value) async {
                setState(() {
                  selectedDistrict = value;
                  selectedAshaWorker = null;
                });
               // await _getASHAWorker();
              },
            ),
            const SizedBox(height: 15),

            Text(
              "Select ASHA Worker",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: blue,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: _openAshaSearchDialog,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      (selectedAshaWorker?.name != null && selectedAshaWorker!.name!.isNotEmpty)
                          ? (selectedAshaWorker?.location != null &&
                          selectedAshaWorker!.location!.isNotEmpty)
                          ? "${selectedAshaWorker!.name} (${selectedAshaWorker!.location})"
                          : selectedAshaWorker!.name!
                          : "Select ASHA Worker",
                     // selectedAshaWorker ?? "Select ASHA Worker",
                      style: const TextStyle(fontSize: 12),
                    ),
                    const Icon(
                      Icons.arrow_drop_down,
                      color: Colors.grey,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            // ✅ **Show Mobile Number Here**
            if (selectedAshaWorker != null && selectedAshaWorker!.mobile != null && selectedAshaWorker!.mobile!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  "(Mobile: ${selectedAshaWorker!.mobile})",
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),

            const SizedBox(height: 15),

            // 🔢 NEW FIELD: Number of ABHA Created
            Text(
              "Number of ABHA Created",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: blue,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: abhaCountController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                hintText: "Enter number (max 300)",
                hintStyle: const TextStyle(fontSize: 12),
                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                if (value.isNotEmpty) {
                  final number = int.tryParse(value);
                  if (number != null && number > 300) {
                    // If user enters more than 300, reset to 300
                    abhaCountController.text = '300';
                    abhaCountController.selection = TextSelection.fromPosition(
                      TextPosition(offset: abhaCountController.text.length),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Maximum limit is 300"),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                }
              },
            ),


            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: saveData,
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(
                Icons.save,
                color: Colors.white,
                size: 18,
              ),
              label: const Text(
                "Save",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),

           /* Text(
              "Select Excel File",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: blue,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickFile,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.file_present,
                      color: Colors.grey,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        selectedFilePath != null
                            ? File(selectedFilePath!).path.split('/').last
                            : "Choose Excel File (.xlsx)",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),

            ElevatedButton.icon(
              onPressed: _uploadData,
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(
                Icons.cloud_upload,
                color: Colors.white,
                size: 18,
              ),
              label: const Text(
                "Upload Data",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),*/
          ],
        ),
      ),
    );
  }
}


class AppLogResponse {
  final String? code;
  final String? message;
  final AppLogData? data;

  AppLogResponse({this.code, this.message, this.data});

  factory AppLogResponse.fromJson(Map<String, dynamic> json) {
    return AppLogResponse(
      code: json['code'],
      message: json['message'],
      data: json['data'] != null ? AppLogData.fromJson(json['data']) : null,
    );
  }
}

class AppLogData {
  final List<AppLogResult>? results;

  AppLogData({this.results});

  factory AppLogData.fromJson(Map<String, dynamic> json) {
    return AppLogData(
      results: json['results'] != null
          ? List<AppLogResult>.from(
          json['results'].map((x) => AppLogResult.fromJson(x)))
          : [],
    );
  }
}

class AppLogResult {
  final String? type;
  final String? id;

  AppLogResult({this.type, this.id});

  factory AppLogResult.fromJson(Map<String, dynamic> json) {
    return AppLogResult(
      type: json['type'],
      id: json['id'],
    );
  }
}

