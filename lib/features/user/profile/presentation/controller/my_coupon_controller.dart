import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class MyCouponController extends GetxController {
  TextEditingController searchController = TextEditingController();

  final List<Map<String, String>> allCoupons = [
    {
      'title': 'Starbucks',
      'code': 'LUMEN-ZARA-10',
      'usedDate': '12/02/2026',
      'expiryDate': '12/02/2026',
      'image': 'https://via.placeholder.com/150'
    },
    {
      'title': 'Adidas',
      'code': 'ADI-SUMMER-20',
      'usedDate': '15/03/2026',
      'expiryDate': '20/03/2026',
      'image': 'https://via.placeholder.com/150'
    },
    {
      'title': 'Nike',
      'code': 'NIKE-RUN-15',
      'usedDate': '10/01/2026',
      'expiryDate': '15/01/2026',
      'image': 'https://via.placeholder.com/150'
    },
    {
      'title': 'Zara',
      'code': 'ZARA-SALE-30',
      'usedDate': '05/04/2026',
      'expiryDate': '10/04/2026',
      'image': 'https://via.placeholder.com/150'
    },
    {
      'title': 'H&M',
      'code': 'HM-STYLE-25',
      'usedDate': '22/05/2026',
      'expiryDate': '28/05/2026',
      'image': 'https://via.placeholder.com/150'
    },
  ];

  var filteredCoupons = <Map<String, String>>[].obs;

  @override
  void onInit() {
    super.onInit();
    filteredCoupons.assignAll(allCoupons);
    searchController.addListener(() {
      filterCoupons(searchController.text);
    });
  }

  void filterCoupons(String query) {
    if (query.isEmpty) {
      filteredCoupons.assignAll(allCoupons);
    } else {
      filteredCoupons.assignAll(allCoupons
          .where((coupon) =>
              coupon['title']!.toLowerCase().contains(query.toLowerCase()) ||
              coupon['code']!.toLowerCase().contains(query.toLowerCase()))
          .toList());
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
