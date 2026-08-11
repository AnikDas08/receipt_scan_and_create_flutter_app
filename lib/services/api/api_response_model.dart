import '../../utils/constants/app_string.dart';

class ApiResponseModel {
  final int? _statusCode;
  final Map<String, dynamic>? _data;

  ApiResponseModel(this._statusCode, this._data);

  bool get isSuccess => _statusCode == 200 || _statusCode == 201;
  int get statusCode => _statusCode ?? 400;

  String get message {
    if (_statusCode == 502) {
      return AppString.startServer;
    }

    if (_data != null && _data!['errorMessages'] is List && (_data!['errorMessages'] as List).isNotEmpty) {
      final List errorList = _data!['errorMessages'] as List;
      final List<String> messages = [];

      for (var item in errorList) {
        if (item is Map) {
          final msg = item['message']?.toString() ?? '';
          final path = item['path']?.toString() ?? '';
          if (msg.isNotEmpty) {
            if (path.isNotEmpty) {
              messages.add('$path: $msg');
            } else {
              messages.add(msg);
            }
          }
        } else if (item != null) {
          messages.add(item.toString());
        }
      }

      if (messages.isNotEmpty) {
        return messages.join('\n');
      }
    }

    return _data?['message']?.toString() ?? AppString.someThingWrong;
  }

  Map<String, dynamic> get data => _data ?? {};
}
