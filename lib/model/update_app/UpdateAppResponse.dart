/// code : "success"
/// message : "App version is Up to date"
/// data : false

class UpdateAppResponse {
  UpdateAppResponse({
      String? code, 
      String? message, 
      bool? data,}){
    _code = code;
    _message = message;
    _data = data;
}

  UpdateAppResponse.fromJson(dynamic json) {
    _code = json['code'];
    _message = json['message'];
    _data = json['data'];
  }
  String? _code;
  String? _message;
  bool? _data;
UpdateAppResponse copyWith({  String? code,
  String? message,
  bool? data,
}) => UpdateAppResponse(  code: code ?? _code,
  message: message ?? _message,
  data: data ?? _data,
);
  String? get code => _code;
  String? get message => _message;
  bool? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    map['message'] = _message;
    map['data'] = _data;
    return map;
  }

}