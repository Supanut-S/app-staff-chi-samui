import 'package:app_staff_order_khaothong_hill/services/base_service.dart';
import 'package:get/get.dart';

class ShopZoneService extends BaseService {
  Future<Response> getShopZones(String branchId, String userId) async {
    final url = 'shop/zone?branchId=$branchId&userId=$userId';
    final response = await get(url);
    return response;
  }

  Future<Response> getTableZones(int branchId, int zoneId) async {
    final url = 'zone/table?branchId=$branchId&zone=$zoneId';
    final response = await get(url);
    return response;
  }
}
