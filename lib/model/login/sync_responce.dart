/// code : "success"
/// message : "App logs successfully recorded."
/// status : "success"
/// data : {"results":[{"type":"app_logs","id":"68f880f42ef8050729dea139"}]}
/// results : [{"type":"app_logs","id":"68df7ebd8c375471cdebdb80"}]

class SyncResponce {
  SyncResponce({
      String? code, 
      String? message, 
      String? status, 
      Data? data, 
      List<Results>? results,}){
    _code = code;
    _message = message;
    _status = status;
    _data = data;
    _results = results;
}

  SyncResponce.fromJson(dynamic json) {
    _code = json['code'];
    _message = json['message'];
    _status = json['status'];
    _data = json['data'] != null ? Data.fromJson(json['data']) : null;
    if (json['results'] != null) {
      _results = [];
      json['results'].forEach((v) {
        _results?.add(Results.fromJson(v));
      });
    }
  }
  String? _code;
  String? _message;
  String? _status;
  Data? _data;
  List<Results>? _results;
SyncResponce copyWith({  String? code,
  String? message,
  String? status,
  Data? data,
  List<Results>? results,
}) => SyncResponce(  code: code ?? _code,
  message: message ?? _message,
  status: status ?? _status,
  data: data ?? _data,
  results: results ?? _results,
);
  String? get code => _code;
  String? get message => _message;
  String? get status => _status;
  Data? get data => _data;
  List<Results>? get results => _results;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    map['message'] = _message;
    map['status'] = _status;
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    if (_results != null) {
      map['results'] = _results?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// type : "app_logs"
/// id : "68df7ebd8c375471cdebdb80"

class Results {
  Results({
      String? type, 
      String? id,}){
    _type = type;
    _id = id;
}

  Results.fromJson(dynamic json) {
    _type = json['type'];
    _id = json['id'];
  }
  String? _type;
  String? _id;
Results copyWith({  String? type,
  String? id,
}) => Results(  type: type ?? _type,
  id: id ?? _id,
);
  String? get type => _type;
  String? get id => _id;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['type'] = _type;
    map['id'] = _id;
    return map;
  }

}

/// results : [{"type":"app_logs","id":"68f880f42ef8050729dea139"}]

class Data {
  Data({
      List<Results>? results,}){
    _results = results;
}

  Data.fromJson(dynamic json) {
    if (json['results'] != null) {
      _results = [];
      json['results'].forEach((v) {
        _results?.add(Results.fromJson(v));
      });
    }
  }
  List<Results>? _results;
Data copyWith({  List<Results>? results,
}) => Data(  results: results ?? _results,
);
  List<Results>? get results => _results;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_results != null) {
      map['results'] = _results?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}
