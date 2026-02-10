import 'package:app_staff_order_khaothong_hill/services/base_service.dart';
import 'package:get/get.dart';

class OrderService extends BaseService {
  Future<Response> getOrders(
    int trnId,
    int zoneId,
    int userId,
    int statusId,
  ) async {
    final url =
        'order?trnId=$trnId&zoneId=$zoneId&userId=$userId&statusId=$statusId';
    final response = await get(url);
    return response;
  }

  Future<Response> getOrdersList(
    int trnId,
  ) async {
    final url = 'order/list?trnId=$trnId';
    final response = await get(url);
    return response;
  }

  Future<Response> getCheckbill(
    int branchId,
    int tableId,
    int memId,
    int payAmount,
    int disCount,
    double serviceCharge,
    double vat,
    int paymentCustId,
    String remark,
    int memCardId,
    int groupRestId,
    int restId,
    int couponCode,
    int creditTermDays,
    int ponO,
    String salesName,
    int flagCustShipAddr,
    int shppingAddr,
    int orderSubId,
  ) async {
    final url =
        'order/checkbill?branchId=$branchId&tableId=$tableId&memId=$memId&payAmount=$payAmount&disCount=$disCount&serviceCharge=$serviceCharge&vat=$vat&paymentCustId=$paymentCustId&remark=$remark&memCardId=$memCardId&groupRestId=$groupRestId&restId=$restId&couponCode=$couponCode&creditTermDays=$creditTermDays&ponO=$ponO&salesName=$salesName&flagCustShipAddr=$flagCustShipAddr&shppingAddr=$shppingAddr&orderSubId=$orderSubId';
    final response = await get(url);
    return response;
  }

  Future<Response> postOrderTable(List<Map<String, dynamic>> data) async {
    final url = 'order/table';
    final response = await post(url, data);
    return response;
  }

  Future<Response> getDetail(
    int tableId,
    int branchId,
    String flagLang,
    int proGroupCatId,
    int proFlagSend,
    int memId,
    int orderSubId,
  ) async {
    final url =
        'order/v2/detail?tableId=$tableId&branchId=$branchId&flagLang=$flagLang&proGroupCatId=$proGroupCatId&proFlagSend=$proFlagSend&memId=$memId&orderSubId=$orderSubId';

    final response = await get(url);
    return response;
  }

  Future<Response> printOrder({
    required String tableId,
    required String branchId,
    required String flagLang,
    required String memID,
    required String createBy,
  }) async {
    final url = 'order/printer';
    final data = {
      'tableId': tableId,
      'branchId': branchId,
      'flagLang': flagLang,
      'memId': memID,
      'createBy': createBy,
    };
    final response = await post(url, data);
    return response;
  }

  Future<Response> getQrHeader(
    int tableId,
    int branchId,
    int memId,
    int orderSubId,
  ) async {
    final url =
        'order/qrorder?tableId=$tableId&branchId=$branchId&memId=$memId&orderSubId=$orderSubId';

    final response = await get(url);
    return response;
  }

  Future<Response> postQrorder({
    required int branchId,
    required int tableId,
    required int creditCustId,
    required int disCountType,
    required int discountPer,
    required int disCountAmt,
    required int tax,
    required int serviceCharge,
    required int printBillFlag,
    required String remark,
    required String strMemSearch,
    required String printBillBy,
  }) async {
    final url = 'order/qrorder';
    final data = {
      'branchId': branchId,
      'tableId': tableId,
      'creditCustId': creditCustId,
      'disCountType': disCountType,
      'discountPer': discountPer,
      'disCountAmt': disCountAmt,
      'tax': tax,
      'serviceCharge': serviceCharge,
      'printBillFlag': printBillFlag,
      'remark': remark,
      'strMemSearch': strMemSearch,
      'printBillBy': printBillBy,
    };
    final response = await post(url, data);
    return response;
  }

  Future<Response> getOrderHeader(
    int tableId,
    int branchId,
    int memId,
    int orderSubId,
  ) async {
    final url =
        'order/header?tableId=$tableId&branchId=$branchId&memId=$memId&orderSubId=$orderSubId';

    final response = await get(url);
    return response;
  }

  Future<Response> postOrderTableByMember(
      List<Map<String, dynamic>> data) async {
    const url = 'order/table/member';
    final response =
        await post(url, data, headers: {'Content-Type': 'application/json'});
    return response;
  }

  Future<Response> postOrderCheckBillByMember(Map<String, dynamic> data) async {
    const url = 'order/check-bill/member';
    final response =
        await post(url, data, headers: {'Content-Type': 'application/json'});
    return response;
  }
}
