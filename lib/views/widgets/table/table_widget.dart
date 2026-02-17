import 'package:flutter/material.dart';

class CustomTableWidget extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final List<String> headers;
  final double dividerThickness;

  const CustomTableWidget({
    Key? key,
    required this.data,
    required this.headers,
    this.dividerThickness = 0.5,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.blueGrey[50], // Header background color
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8.0),
              topRight: Radius.circular(8.0),
            ),
          ),
          child: Row(
            children: headers.map((header) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    header,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        // Divider below the header row
        Divider(thickness: dividerThickness, color: Colors.grey[300]),
        // Data rows
        ...data.map((row) {
          return Column(
            children: [
              Row(
                children: row.entries.map((entry) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        entry.value.toString(),
                        textAlign: TextAlign.center,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.black),
                      ),
                    ),
                  );
                }).toList(),
              ),
              Divider(thickness: dividerThickness, color: Colors.grey[300]),
            ],
          );
        }).toList(),
      ],
    );
  }
}
