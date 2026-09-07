import '../../../services/api/api_service.dart';
import '../../../config/api/api_end_point.dart';
import '../data/model/notification_model.dart';

Future<List<NotificationModel>> notificationRepository(int page) async {
  try {
    final response = await ApiService.get(
      '${ApiEndPoint.myNotifications}?page=$page',
    );

    if (response.statusCode != 200) {
      throw Exception(response.message);
    }

    final data = response.data['data'];
    final List<dynamic> rawList =
        data is Map ? (data['data'] ?? []) : (data is List ? data : []);

    return rawList.map((e) => NotificationModel.fromJson(e)).toList();
  } catch (e) {
    rethrow;
  }
}
