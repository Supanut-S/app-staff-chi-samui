class MenuOption {
  int id;
  String description;
  int price;
  bool isSelected;
  String catRemarkName;
  int catRemarkId;
  String catRemarkOption;
  int catRemarkNumber;
  String catRemarkRequired;

  MenuOption(
      {required this.id,
      required this.description,
      required this.price,
      this.isSelected = false,
      this.catRemarkName = '',
      this.catRemarkId = 0,
      this.catRemarkOption = 'N',
      this.catRemarkRequired = 'N',
      this.catRemarkNumber = 0});
}
