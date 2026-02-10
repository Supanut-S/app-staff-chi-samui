import 'package:get/get.dart';
import 'package:app_staff_order_khaothong_hill/services/report_service.dart';
import 'package:intl/intl.dart';

class ReportController extends GetxController {
  final ReportService _reportService = Get.put(ReportService());
  var reportData = [].obs;
  var isLoading = true.obs;
  var startDate = Rx<DateTime?>(DateTime.now());
  var endDate = Rx<DateTime?>(DateTime.now().add(const Duration(days: 1)));
  var selectedReportType = 3.obs;

  @override
  void onInit() {
    super.onInit();
    fetchReportData();
  }

  void updateStartDate(DateTime? date) {
    startDate.value = date;
  }

  void updateEndDate(DateTime? date) {
    endDate.value = date;
  }

  void updateSelectedReportType(int newValue) {
    selectedReportType.value = newValue;
  }

  void clearData() {
    startDate.value = DateTime.now();
    endDate.value = DateTime.now().add(const Duration(days: 1));
    selectedReportType.value = 3;
    fetchReportData();
  }

  Future<void> fetchReportData() async {
    try {
      isLoading.value = true;
      final zone = Get.arguments['zoneId'];

      final typeId = selectedReportType.value;
      String dateFrom = startDate.value != null
          ? DateFormat('yyyyMMdd').format(startDate.value!)
          : '';
      String dateTo = endDate.value != null
          ? DateFormat('yyyyMMdd').format(endDate.value!)
          : '';

      final response =
          await _reportService.getReport(zone, typeId, dateFrom, dateTo);
      if (response.statusCode == 200) {
        reportData.value = response.body['data'];
      } else {
        print('Failed to fetch report data: ${response.statusText}');
      }
    } catch (e) {
      print('Exception occurred: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
