class DbSchema {
  static const String userMaster = '''
    user_id INTEGER PRIMARY KEY AUTOINCREMENT,
    mobile_number TEXT,
    abha_setting TEXT,
    isactive INTEGER  NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL 
  ''';

  static const String offlineAppLogData = '''
    offlineAppLogData_id INTEGER PRIMARY KEY AUTOINCREMENT,
    request TEXT,
    isSync INTEGER  NOT NULL,
    user_id INTEGER  NOT NULL,
    isactive INTEGER  NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL 
  ''';
}
