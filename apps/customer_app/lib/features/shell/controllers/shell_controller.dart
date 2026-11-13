import 'package:get/get.dart';

/// يملك التبويب المفتوح في الشريط السفلي.
class ShellController extends GetxController {
  final index = 0.obs;

  void select(int value) {
    if (value == index.value) return;
    index.value = value;
  }
}
