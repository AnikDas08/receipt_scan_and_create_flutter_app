import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rizipt_receipt_app/component/appbar/common_app_bar_screen.dart';
import 'package:rizipt_receipt_app/component/text/common_text.dart';
import 'package:rizipt_receipt_app/utils/constants/app_colors.dart';

import '../controller/faq_controller.dart';

class FaqsScreen extends StatefulWidget {
  const FaqsScreen({super.key});

  @override
  State<FaqsScreen> createState() => _FaqsScreenState();
}

class _FaqsScreenState extends State<FaqsScreen> {
  late final FaqsController _c;

  @override
  void initState() {
    super.initState();
    _c = Get.isRegistered<FaqsController>()
        ? Get.find<FaqsController>()
        : Get.put(FaqsController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: "FAQ's"),
      body: Obx(() {
        if (_c.isLoading.value) {
          return Center(
            child: Platform.isIOS
                ? const CupertinoActivityIndicator(radius: 16)
                : const CircularProgressIndicator(
                    color: AppColors.primaryColor,
                  ),
          );
        }

        if (_c.faqs.isEmpty) {
          return Center(
            child: Text(
              "No FAQs available",
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.secondaryText,
              ),
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          itemCount: _c.faqs.length,
          separatorBuilder: (_, __) => SizedBox(height: 10.h),
          itemBuilder: (context, index) {
            final faq = _c.faqs[index];
            return Obx(() {
              final bool isExpanded = _c.expandedIndex.value == index;
              return _buildFaqItem(faq, index, isExpanded);
            });
          },
        );
      }),
    );
  }
  
  Widget _buildFaqItem(FaqModel faq, int index, bool isExpanded) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      padding: EdgeInsets.symmetric(vertical: 8.h),
      margin: EdgeInsets.symmetric(vertical: 4.h),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: Color(0xff99A1AF80).withOpacity(0.5),
          width: 0.5
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => _c.toggleFaq(index),
          borderRadius: BorderRadius.circular(12),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question row + icon
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: AppText(
                        text: faq.question,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textColor,
                        textAlign: TextAlign.left,
                        maxLines: 3,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    // Animated +/- icon
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: animation,
                        child: child,
                      ),
                      child: Icon(
                        isExpanded ? Icons.remove : Icons.add,
                        key: ValueKey(isExpanded),
                        color: AppColors.textColor,
                        size: 22,
                      ),
                    ),
                  ],
                ),

                // Answer — animated reveal
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: EdgeInsets.only(top: 14.h),
                    child: AppText(
                      text: faq.answer,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.secondaryText,
                      textAlign: TextAlign.left,
                      maxLines: 10,
                    ),
                  ),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 280),
                  sizeCurve: Curves.easeInOut,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}