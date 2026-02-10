import 'package:app_staff_order_khaothong_hill/services/base_service.dart';
import 'package:get/get.dart';

class MenuOrderService extends BaseService {
  Future<Response> getCategory(int type, int tableId) async {
    final url = 'category?type=$type&tableId=$tableId';
    final response = await get(url);
    return response;
  }

  Future<Response> getProduct(
      int catId, int zoneId, int memId, int tableId) async {
    final url =
        'product?catId=$catId&zoneId=$zoneId&memId=$memId&tableId=$tableId';
    final response = await get(url);
    return response;
  }

  Future<Response> getOrderRemark(int productId) async {
    final url = 'product/item?productId=$productId';
    final response = await get(url);
    return response;
  }

  Future<Response> getCategoryGroup(int id) async {
    final url = 'category/group?id=$id';
    final response = await get(url);
    return response;
  }
}
