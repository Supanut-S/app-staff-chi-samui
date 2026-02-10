import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart'; // For localization

class CustomDateRangePicker extends StatefulWidget {
  final Function(DateTime?, DateTime?)? onDateRangeSelected;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;

  const CustomDateRangePicker({
    Key? key,
    this.onDateRangeSelected,
    this.initialStartDate,
    this.initialEndDate,
  }) : super(key: key);

  @override
  _CustomDateRangePickerState createState() => _CustomDateRangePickerState();
}

class _CustomDateRangePickerState extends State<CustomDateRangePicker> {
  DateTime? startDate;
  DateTime? endDate;
  @override
  void initState() {
    super.initState();
    startDate = widget.initialStartDate;
    endDate = widget.initialEndDate;
  }

  void _selectStartDate(BuildContext context) async {
    final DateTime lastDate = DateTime.now().add(const Duration(days: 365 * 5));

    final DateTime? picked = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: ThanvasuCafe_StaffOrderColors.darkRed.shade50,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: DatePickerDialog(
              initialDate: startDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: lastDate,
              helpText: 'select_range'.tr,
              cancelText: 'cancel'.tr,
              confirmText: 'confirm'.tr,
              fieldHintText: 'input_date'.tr,
              fieldLabelText: 'start_date'.tr),
        );
      },
    );

    if (picked != null) {
      setState(() {
        startDate = picked;
        if (endDate != null && endDate!.isBefore(startDate!)) {
          endDate = startDate;
        }
      });

      if (startDate != null && endDate != null) {
        widget.onDateRangeSelected?.call(startDate, endDate);
      }
    }
  }

  void _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: ThanvasuCafe_StaffOrderColors.darkRed.shade50,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: DatePickerDialog(
              initialDate: endDate ??
                  (startDate ?? DateTime.now()).add(const Duration(days: 1)),
              firstDate: startDate ?? DateTime.now(),
              lastDate: DateTime(2025),
              helpText: 'select_range'.tr,
              cancelText: 'cancel'.tr,
              confirmText: 'confirm'.tr,
              fieldHintText: 'input_date'.tr,
              fieldLabelText: 'end_date'.tr),
        );
      },
    );

    if (picked != null) {
      setState(() {
        endDate = picked;
      });

      if (startDate != null && endDate != null) {
        widget.onDateRangeSelected?.call(startDate, endDate);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 30,
          child: TextButton.icon(
            icon: Icon(Icons.calendar_month, color: Colors.grey.shade600),
            label: Text(
              startDate == null
                  ? 'start_date'.tr
                  : formatter.format(startDate!),
              style: const TextStyle(fontSize: 10),
            ),
            onPressed: () => _selectStartDate(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5.0),
              ),
              side: BorderSide(color: Colors.grey.shade300),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
            ),
          ),
        ),
        const SizedBox(width: 20),
        SizedBox(
          height: 30,
          child: TextButton.icon(
            icon: Icon(Icons.calendar_month, color: Colors.grey.shade600),
            label: Text(
              endDate == null ? 'end_date'.tr : formatter.format(endDate!),
              style: const TextStyle(fontSize: 10),
            ),
            onPressed: () => _selectEndDate(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5.0),
              ),
              side: BorderSide(color: Colors.grey.shade300),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
            ),
          ),
        ),
      ],
    );
  }
}
