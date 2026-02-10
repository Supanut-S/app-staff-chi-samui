import 'package:app_staff_order_khaothong_hill/services/base_service.dart';
import 'package:get/get.dart';

class RestService extends BaseService {
  Future<Response> getRest(int branch) async {
    final url = 'rest/branch/$branch';
    final response = await get(url);
    return response;
  }

  Future<Response> getRestInfo() async {
    final url = 'rest-info';
    final response = await get(url);
    return response;
  }
}
