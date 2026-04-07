import 'package:merchant/commons/views/cached_image.dart';
import 'package:merchant/commons/views/custom_screen.dart';
import 'package:merchant/constants/app_constants.dart';
import 'package:merchant/style/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:merchant/utils/screen_util_extensions.dart';
import 'package:get/get.dart';
import 'package:merchant/style/app_text_style.dart';
import 'package:url_launcher/url_launcher.dart';
import 'notifycation_detail_controller.dart';

class NotifycationDetailPage extends GetView<NotifycationDetailController> {
  const NotifycationDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => CustomScreen(
        backgroundColor: AppColors.backgroundColor24,
        title: controller.notification.value.title ?? "",
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final notification = controller.notification.value;
    final payload = notification.payload;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CachedImage(
          url: "${AppConstants.domainImage}/${(notification.image ?? "")}",
          width: Get.width,
          height: 196.h,
          fit: BoxFit.cover,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 24.w),
              Text(
                "notification_detail".tr,
                style: AppTextStyles.bold14().copyWith(
                  color: AppColors.grayscaleColor80,
                ),
              ),
              SizedBox(height: 8.w),
              Text(
                notification.message ?? "",
                style: AppTextStyles.regular14().copyWith(
                  color: AppColors.grayscaleColor80,
                ),
              ),

              // --- PHẦN LOGIC KIỂM TRA LINK Ở ĐÂY ---
              if (payload?.type == "LINK") ...[
                SizedBox(height: 16.w),
                GestureDetector(
                  onTap: () async {
                    final targetUrl = payload?.targetUrl?.toString();
                    final uri = Uri.parse(targetUrl!);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                  child: Text(
                    "Cập nhật ứng dụng ngay tại đây", // Hoặc dùng targetUrl nếu muốn hiện link
                    style: AppTextStyles.regular14().copyWith(
                      color: Colors.blue, // Màu xanh đặc trưng của link
                      decoration:
                          TextDecoration.underline, // Gạch chân cho giống link
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
