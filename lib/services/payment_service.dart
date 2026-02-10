import 'package:app_staff_order_khaothong_hill/services/base_service.dart';
import 'package:get/get.dart';

class PaymentService extends BaseService {
  Future<Response> postPayment(Map<String, dynamic> data) async {
    final url = 'payment';
    final response = await post(url, data);
    return response;
  }

  Future<Response> putStatus(Map<String, dynamic> data) async {
    final url = 'payment/status';
    final response = await put(url, data);
    return response;
  }
}
