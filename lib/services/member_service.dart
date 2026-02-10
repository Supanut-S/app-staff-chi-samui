import 'package:app_staff_order_khaothong_hill/services/base_service.dart';
import 'package:get/get.dart';

class MemberService extends BaseService {
  Future<Response> putMemberpoint(Map<String, dynamic> data) async {
    final url = 'member/point';
    final response = await put(url, data);
    return response;
  }
}
