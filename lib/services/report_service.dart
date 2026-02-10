import 'package:app_staff_order_khaothong_hill/services/base_service.dart';
import 'package:get/get.dart';

class ReportService extends BaseService {
  Future<Response> getReport(
    int zone,
    int typeId,
    String dateFrom,
    String dateTo,
  ) async {
    final url =
        'report?zoneId=$zone&typeId=$typeId&dateFrom=$dateFrom&dateTo=$dateTo';
    final response = await get(url);
    return response;
  }
}
