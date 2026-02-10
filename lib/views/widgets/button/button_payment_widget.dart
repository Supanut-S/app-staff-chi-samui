import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';
import 'package:flutter/material.dart';

class PaymentMethodWidget extends StatelessWidget {
  final String? imageName;
  final String? titleMethodName;
  final String methodName;
  final VoidCallback onTap;
  final bool isSelected;
  final IconData? icon;
  final int? tableCountOrder;
  final int? tablePrintBill;

  const PaymentMethodWidget({
    Key? key,
    this.imageName,
    required this.methodName,
    this.titleMethodName,
    required this.onTap,
    required this.isSelected,
    this.icon,
    this.tableCountOrder = 0,
    this.tablePrintBill = 0,
  }) : super(key: key);

  Color _getBackgroundColor() {
    if (tableCountOrder == 0) {
      return isSelected ? ThanvasuCafe_StaffOrderColors.darkRed : Colors.white;
    }

    if (tableCountOrder! > 0 && tablePrintBill == 3) {
      return Colors.red;
    } else if (tableCountOrder! > 0 && tablePrintBill == 2) {
      return ThanvasuCafe_StaffOrderColors.blue.shade100;
    } else if (tableCountOrder! > 0 && tablePrintBill == 1) {
      return Colors.orange;
    } else if (tableCountOrder! > 0) {
      return Colors.blue;
    }

    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      color: _getBackgroundColor(),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (imageName != null && imageName!.isNotEmpty)
                Flexible(
                  flex: 2,
                  child: Image.asset(
                    '$imageName',
                    width: 50,
                    height: 50,
                    fit: BoxFit.contain,
                  ),
                ),
              if (icon != null)
                Flexible(
                  flex: 2,
                  child: Icon(
                    icon,
                    size: 35,
                    color: isSelected ? Colors.white : null,
                  ),
                ),
              if (titleMethodName != null && titleMethodName!.isNotEmpty)
                Flexible(
                  flex: 1,
                  child: Text(
                    titleMethodName!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              Flexible(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    methodName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.0,
                      color: isSelected ? Colors.white : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
