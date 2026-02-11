/// code : "success"
/// message : "Login successful"
/// data : {"_id":"68e4d55997e4a7a1f6cae947","userId":"39d007ba-0746-4301-876c-6aff861635f4","name":"Rohit Chavan","email":"rohit.chavan@holofx.io","mobile":"9702713057","userType":"State Resource","status":"enabled","createdAt":"2025-10-07T08:54:49.857Z"}

class LoginResponse {
  LoginResponse({
      String? code, 
      String? message, 
      Data? data,}){
    _code = code;
    _message = message;
    _data = data;
}

  LoginResponse.fromJson(dynamic json) {
    _code = json['code'];
    _message = json['message'];
    _data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
  String? _code;
  String? _message;
  Data? _data;
LoginResponse copyWith({  String? code,
  String? message,
  Data? data,
}) => LoginResponse(  code: code ?? _code,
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

/// _id : "68e4d55997e4a7a1f6cae947"
/// userId : "39d007ba-0746-4301-876c-6aff861635f4"
/// name : "Rohit Chavan"
/// email : "rohit.chavan@holofx.io"
/// mobile : "9702713057"
/// userType : "State Resource"
/// status : "enabled"
/// createdAt : "2025-10-07T08:54:49.857Z"

class Data {
  Data({
      String? id, 
      String? userId, 
      String? name, 
      String? email, 
      String? mobile, 
      String? userType, 
      String? status, 
      String? createdAt,}){
    _id = id;
    _userId = userId;
    _name = name;
    _email = email;
    _mobile = mobile;
    _userType = userType;
    _status = status;
    _createdAt = createdAt;
}

  Data.fromJson(dynamic json) {
    _id = json['_id'];
    _userId = json['userId'];
    _name = json['name'];
    _email = json['email'];
    _mobile = json['mobile'];
    _userType = json['userType'];
    _status = json['status'];
    _createdAt = json['createdAt'];
  }
  String? _id;
  String? _userId;
  String? _name;
  String? _email;
  String? _mobile;
  String? _userType;
  String? _status;
  String? _createdAt;
Data copyWith({  String? id,
  String? userId,
  String? name,
  String? email,
  String? mobile,
  String? userType,
  String? status,
  String? createdAt,
}) => Data(  id: id ?? _id,
  userId: userId ?? _userId,
  name: name ?? _name,
  email: email ?? _email,
  mobile: mobile ?? _mobile,
  userType: userType ?? _userType,
  status: status ?? _status,
  createdAt: createdAt ?? _createdAt,
);
  String? get id => _id;
  String? get userId => _userId;
  String? get name => _name;
  String? get email => _email;
  String? get mobile => _mobile;
  String? get userType => _userType;
  String? get status => _status;
  String? get createdAt => _createdAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['_id'] = _id;
    map['userId'] = _userId;
    map['name'] = _name;
    map['email'] = _email;
    map['mobile'] = _mobile;
    map['userType'] = _userType;
    map['status'] = _status;
    map['createdAt'] = _createdAt;
    return map;
  }

}