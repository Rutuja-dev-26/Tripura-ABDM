/// code : "success"
/// message : "All-time reward points calculated."
/// data : {"userId":"39d007ba-0746-4301-876c-6aff861635f4","totalAbhaCreated":13,"rewardPoints":13}

class GetReward {
  GetReward({
      String? code, 
      String? message, 
      Data? data,}){
    _code = code;
    _message = message;
    _data = data;
}

  GetReward.fromJson(dynamic json) {
    _code = json['code'];
    _message = json['message'];
    _data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
  String? _code;
  String? _message;
  Data? _data;
GetReward copyWith({  String? code,
  String? message,
  Data? data,
}) => GetReward(  code: code ?? _code,
  message: message ?? _message,
  data: data ?? _data,
);
  String? get code => _code;
  String? get message => _message;
  Data? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    map['message'] = _message;
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    return map;
  }

}

/// userId : "39d007ba-0746-4301-876c-6aff861635f4"
/// totalAbhaCreated : 13
/// rewardPoints : 13

class Data {
  Data({
      String? userId, 
      num? totalAbhaCreated, 
      num? rewardPoints,}){
    _userId = userId;
    _totalAbhaCreated = totalAbhaCreated;
    _rewardPoints = rewardPoints;
}

  Data.fromJson(dynamic json) {
    _userId = json['userId'];
    _totalAbhaCreated = json['totalAbhaCreated'];
    _rewardPoints = json['rewardPoints'];
  }
  String? _userId;
  num? _totalAbhaCreated;
  num? _rewardPoints;
Data copyWith({  String? userId,
  num? totalAbhaCreated,
  num? rewardPoints,
}) => Data(  userId: userId ?? _userId,
  totalAbhaCreated: totalAbhaCreated ?? _totalAbhaCreated,
  rewardPoints: rewardPoints ?? _rewardPoints,
);
  String? get userId => _userId;
  num? get totalAbhaCreated => _totalAbhaCreated;
  num? get rewardPoints => _rewardPoints;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['userId'] = _userId;
    map['totalAbhaCreated'] = _totalAbhaCreated;
    map['rewardPoints'] = _rewardPoints;
    return map;
  }

}