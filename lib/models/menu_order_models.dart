class MenuItem {
  final String name;
  final String? nameTH;
  final String? nameEN;
  final String price;
  final String type;
  final bool requiresRemarks;
  final String remark;
  final int id;
  final String imageUrl;
  final String? productImage;

  int quantity;

  MenuItem({
    required this.id,
    required this.name,
    required this.nameTH,
    required this.nameEN,
    required this.price,
    required this.type,
    this.remark = '',
    this.requiresRemarks = false,
    required this.imageUrl,
    this.quantity = 0,
    this.productImage,
  });
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MenuItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class CategoryGroup {
  final int groupCatId;
  final String groupCatName;
  final String? groupCatNameTH;
  final String? groupCatNameEN;
  final int discountGroupId;
  final String groupCatColour;
  final int groupCatSort;
  final String groupCatFlagUse;

  CategoryGroup({
    required this.groupCatId,
    required this.groupCatName,
    required this.groupCatNameTH,
    required this.groupCatNameEN,
    required this.discountGroupId,
    required this.groupCatColour,
    required this.groupCatSort,
    required this.groupCatFlagUse,
  });

  factory CategoryGroup.fromJson(Map<String, dynamic> json) {
    return CategoryGroup(
      groupCatId: json['GroupCatID'],
      groupCatName: json['GroupCatName'],
      groupCatNameTH: json['GroupCatNameTH'],
      groupCatNameEN: json['GroupCatNameEN'],
      discountGroupId: json['DiscountGroupID'],
      groupCatColour: json['GroupCatColour'],
      groupCatSort: json['GroupCatSort'],
      groupCatFlagUse: json['GroupCatFlagUse'],
    );
  }
}
