import 'package:flutter/material.dart';
import 'package:ThanvasuCafe_StaffOrder/views/widgets/colors/thanvasuApp_colors.dart';

class MenuItemWidget extends StatelessWidget {
  final String title;
  final String imagePath;
  final VoidCallback onTap;

  const MenuItemWidget({
    Key? key,
    required this.title,
    required this.imagePath,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(10.0, 0, 10.0, 8.0),
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.0),
            boxShadow: [
              BoxShadow(
                color: ThanvasuCafe_StaffOrderColors.darkblue.shade50,
                blurRadius: 3.0,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6.0),
                  child: Image.asset(
                    imagePath,
                    width: 80.0,
                    height: 80.0,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 15),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: ThanvasuCafe_StaffOrderColors.darkblue.shade100,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
