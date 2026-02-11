/// code : "success"
/// message : "Daily reward summary generated for 2 days."
/// data : [{"date":"2025-10-07","rewardPoints":4},{"date":"2025-10-15","rewardPoints":1}]

class GetRewardSummary {
  GetRewardSummary({
      String? code, 
      String? message, 
      List<DataSummary>? data,}){
    _code = code;
    _message = message;
    _data = data;
}

  GetRewardSummary.fromJson(dynamic json) {
    _code = json['code'];
    _message = json['message'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(DataSummary.fromJson(v));
      });
    }
  }
  String? _code;
  String? _message;
  List<DataSummary>? _data;
GetRewardSummary copyWith({  String? code,
  String? message,
  List<DataSummary>? data,
}) => GetRewardSummary(  code: code ?? _code,
  message: message ?? _message,
  data: data ?? _data,
);
  String? get code => _code;
  String? get message => _message;
  List<DataSummary>? get data => _data;

  set data(List<DataSummary>? value) {
    _data = value;
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    map['message'] = _message;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// date : "2025-10-07"
/// rewardPoints : 4

class DataSummary {
  DataSummary({
      String? date, 
      num? rewardPoints,}){
    _date = date;
    _rewardPoints = rewardPoints;
}

  DataSummary.fromJson(dynamic json) {
    _date = json['date'];
    _rewardPoints = json['rewardPoints'];
  }
  String? _date;
  num? _rewardPoints;
  DataSummary copyWith({  String? date,
  num? rewardPoints,
}) => DataSummary(  date: date ?? _date,
  rewardPoints: rewardPoints ?? _rewardPoints,
);
  String? get date => _date;
  num? get rewardPoints => _rewardPoints;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['date'] = _date;
    map['rewardPoints'] = _rewardPoints;
    return map;
  }

}