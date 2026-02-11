/// code : "success"
/// message : "Usertype fetched"
/// data : [{"value":"ASHA","text":"ASHA","id":1,"isCommissionActive":"Yes","commission_amount":12,"valid_flag":1,"master_status":1},{"value":"State Resource","text":"State Resource","id":2,"isCommissionActive":"Yes","commission_amount":10,"valid_flag":1,"master_status":1},{"value":"State volunteer","text":"State volunteer","id":3,"isCommissionActive":"Yes","commission_amount":200,"valid_flag":1,"master_status":1},{"value":"Block Officer","text":"Block Officer","id":7,"isCommissionActive":"Yes","commission_amount":12,"valid_flag":1,"master_status":1}]

class UserType {
  UserType({
      String? code, 
      String? message, 
      List<TypeData>? data,}){
    _code = code;
    _message = message;
    _data = data;
}

  UserType.fromJson(dynamic json) {
    _code = json['code'];
    _message = json['message'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(TypeData.fromJson(v));
      });
    }
  }
  String? _code;
  String? _message;
  List<TypeData>? _data;
UserType copyWith({  String? code,
  String? message,
  List<TypeData>? data,
}) => UserType(  code: code ?? _code,
  message: message ?? _message,
  data: data ?? _data,
);
  String? get code => _code;
  String? get message => _message;
  List<TypeData>? get data => _data;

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

/// value : "ASHA"
/// text : "ASHA"
/// id : 1
/// isCommissionActive : "Yes"
/// commission_amount : 12
/// valid_flag : 1
/// master_status : 1

class TypeData {
  TypeData({
      String? value, 
      String? text, 
      num? id, 
      String? isCommissionActive, 
      num? commissionAmount, 
      num? validFlag, 
      num? masterStatus,}){
    _value = value;
    _text = text;
    _id = id;
    _isCommissionActive = isCommissionActive;
    _commissionAmount = commissionAmount;
    _validFlag = validFlag;
    _masterStatus = masterStatus;
}

  TypeData.fromJson(dynamic json) {
    _value = json['value'];
    _text = json['text'];
    _id = json['id'];
    _isCommissionActive = json['isCommissionActive'];
    _commissionAmount = json['commission_amount'];
    _validFlag = json['valid_flag'];
    _masterStatus = json['master_status'];
  }
  String? _value;
  String? _text;
  num? _id;
  String? _isCommissionActive;
  num? _commissionAmount;
  num? _validFlag;
  num? _masterStatus;
  TypeData copyWith({  String? value,
  String? text,
  num? id,
  String? isCommissionActive,
  num? commissionAmount,
  num? validFlag,
  num? masterStatus,
}) => TypeData(  value: value ?? _value,
  text: text ?? _text,
  id: id ?? _id,
  isCommissionActive: isCommissionActive ?? _isCommissionActive,
  commissionAmount: commissionAmount ?? _commissionAmount,
  validFlag: validFlag ?? _validFlag,
  masterStatus: masterStatus ?? _masterStatus,
);
  String? get value => _value;
  String? get text => _text;
  num? get id => _id;
  String? get isCommissionActive => _isCommissionActive;
  num? get commissionAmount => _commissionAmount;
  num? get validFlag => _validFlag;
  num? get masterStatus => _masterStatus;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['value'] = _value;
    map['text'] = _text;
    map['id'] = _id;
    map['isCommissionActive'] = _isCommissionActive;
    map['commission_amount'] = _commissionAmount;
    map['valid_flag'] = _validFlag;
    map['master_status'] = _masterStatus;
    return map;
  }

}