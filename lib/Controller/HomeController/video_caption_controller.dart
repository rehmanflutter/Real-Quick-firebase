import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/state_manager.dart';

/// Font item: display name + Google Font family name. First 4 are free, rest premium.
class CaptionFontItem {
  final String name;
  final String family;
  final bool isPremium;
  CaptionFontItem(this.name, this.family, {this.isPremium = false});
}

class VideoCaptionController extends GetxController {
  RxDouble hueValue = 0.15.obs;
  Rx<Color> selectedColor = Rx<Color>(Colors.yellow);

  void updateColor(double hue) {
    hueValue.value = hue;
    selectedColor.value = HSVColor.fromAHSV(1, hue * 360, 1, 1).toColor();
  }

  void setColor(Color color) {
    selectedColor.value = color;
    final hsv = HSVColor.fromColor(color);
    hueValue.value = hsv.hue / 360;
  }

  void resetStyle() {
    selectedWeight.value = 'Regular';
    textSize.value = 16.0;
    opacity.value = 1.0;
    setColor(AppColors.primaryColor);
  }

  TextEditingController captionController = TextEditingController();

  RxDouble textSize = 16.0.obs;
  RxDouble opacity = 1.0.obs;

  /// First 4 fonts free, rest premium
  static const int freeFontCount = 4;
  static final List<CaptionFontItem> fontItems = [
    CaptionFontItem('Roboto', 'Roboto'),
    CaptionFontItem('Poppins', 'Poppins'),
    CaptionFontItem('Lato', 'Lato'),
    CaptionFontItem('Open Sans', 'OpenSans'),
    CaptionFontItem('Oswald', 'Oswald', isPremium: true),
    CaptionFontItem('Playfair Display', 'PlayfairDisplay', isPremium: true),
    CaptionFontItem('Pacifico', 'Pacifico', isPremium: true),
    CaptionFontItem('Dancing Script', 'DancingScript', isPremium: true),
    CaptionFontItem('Bebas Neue', 'BebasNeue', isPremium: true),
    CaptionFontItem('Montserrat', 'Montserrat', isPremium: true),
  ];

  RxInt selectedFontIndex = 0.obs;

  String get selectedFontFamily {
    if (selectedFontIndex.value >= 0 && selectedFontIndex.value < fontItems.length) {
      return fontItems[selectedFontIndex.value].family;
    }
    return 'Roboto';
  }

  bool isFontLocked(int index) {
    if (index < 0 || index >= fontItems.length) return false;
    return fontItems[index].isPremium;
  }

  /// Caption position: top, center, bottom
  static const List<String> positionOptions = ['top', 'center', 'bottom'];
  RxInt selectedPositionIndex = 2.obs; // default bottom

  String get selectedPosition {
    if (selectedPositionIndex.value >= 0 && selectedPositionIndex.value < positionOptions.length) {
      return positionOptions[selectedPositionIndex.value];
    }
    return 'bottom';
  }

  List<String> fontList = ['All', 'Free', 'Stylish'];
  RxInt selectedFontStyle = 1.obs;
  List<String> textWeight = ['Light', 'Regular', 'Medium', 'Bold'];
  RxString selectedWeight = 'Regular'.obs;
}
