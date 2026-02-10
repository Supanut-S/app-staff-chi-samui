import 'package:app_staff_order_khaothong_hill/services/base_service.dart';
import 'package:get/get.dart';

class ConfigService extends BaseService {
  Future<Response> getConfig(int type) async {
    final url = 'config/application?type=$type';
    final response = await get(url);
    return response;
  }
}
