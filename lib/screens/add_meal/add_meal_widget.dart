
// ignore_for_file: duplicate_ignore, unused_element
import 'package:app_snake_case/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

// ignore: unused_element
Widget title(IconData icon, String text) => Row(
    children: [
      Icon(icon, color: kGreen, size: 26.sp),
      SizedBox(width: 2.w),
      Text(
        text,
        style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.w800),
      ),
    ],
  );
  // ignore: unused_element
  Widget sub(String text) => Padding(
    padding: EdgeInsets.only(bottom: 1.2.h),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
        color: Colors.grey[700],
      ),
    ),
  );

  Widget field({
    required String label,
    required TextEditingController ctrl,
    IconData? icon,
    String? hint,
    String? suffix,
    bool text = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 0.8.h),
          TextField(
            controller: ctrl,
            style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w600),
            textCapitalization: text
                ? TextCapitalization.sentences
                : TextCapitalization.none,
            keyboardType: text
                ? TextInputType.text
                : const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(fontSize: 16.sp, color: Colors.grey[400]),
              prefixIcon: icon == null
                  ? null
                  : Icon(icon, size: 26, color: kGreen),
              suffixText: suffix,
              suffixStyle: TextStyle(fontSize: 15.sp, color: Colors.grey[600]),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.w,
                vertical: 2.1.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: kGreen, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget pickTile(IconData icon, String text, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.2.h),
        decoration: cardDeco(),
        child: Row(
          children: [
            Icon(icon, color: kGreen, size: 26.sp),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }