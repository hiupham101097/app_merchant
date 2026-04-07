import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:merchant/commons/views/app_button.dart';
import 'package:merchant/commons/views/item_location.dart';
import 'package:merchant/features/info_profile/edit_profile.dart/edit_profile_controller.dart';

import 'package:merchant/style/app_colors.dart';
import 'package:merchant/style/app_text_style.dart';
import 'package:merchant/utils/screen_util_extensions.dart';
import 'package:merchant/utils/validators/validator.dart';

import 'package:merchant/commons/views/app_text_field.dart';

class EditProfileStorePage extends GetView<EditProfileStoreController> {
  const EditProfileStorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor24,
        appBar: AppBar(
          title: Text(
            "Chỉnh sửa cửa hàng",
            style: AppTextStyles.bold14().copyWith(
              color: AppColors.grayscaleColor80,
            ),
          ),
          centerTitle: true,

          /// ✅ SAVE BUTTON
          actions: [
            Obx(
              () => IconButton(
                onPressed: controller.validate.value ? controller.onSave : null,
                icon: FaIcon(
                  FontAwesomeIcons.check,
                  size: 14.w,
                  color:
                      controller.validate.value
                          ? AppColors.grayscaleColor80
                          : AppColors.grayscaleColor40,
                ),
              ),
            ),
          ],

          leading: IconButton(
            icon: FaIcon(
              FontAwesomeIcons.chevronLeft,
              size: 14.w,
              color: AppColors.grayscaleColor80,
            ),
            onPressed: () => Get.back(),
          ),

          backgroundColor: Colors.transparent,
          elevation: 0,
        ),

        body: SingleChildScrollView(
          child: Padding(padding: EdgeInsets.all(12.w), child: _buildBody()),
        ),

        bottomNavigationBar: Obx(
          () => Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                // ignore: deprecated_member_use
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
              ],
            ),
            child: AppButton(
              title: "Lưu",
              isEnable: controller.validate.value,
              onPressed: () {
                FocusScope.of(Get.context!).unfocus();

                if (controller.formKey.currentState!.validate()) {
                  controller.onSave();
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Obx(
      () => Form(
        key: controller.formKey,
        child: Column(
          children: [
            TitleDefaultTextField(
              focusNode: controller.nameFocusNode,
              controller: controller.nameController,
              title: "Tên cửa hàng",
              hintText: "Nhập tên cửa hàng",
              validator: (value) => Validator.textValidation(value),
            ),

            SizedBox(height: 24.h),

            TitleDefaultTextField(
              focusNode: controller.phoneFocusNode,
              controller: controller.phoneController,
              title: "phone_number".tr,
              enable: true,
              readOnly: true,
              hintText: "+84123456789",
              // validator: (value) => Validator.phoneValidation(value),
              textInputType: TextInputType.number,
            ),
            SizedBox(height: 24.h),
            TitleDefaultTextField(
              focusNode: controller.emailFocusNode,
              controller: controller.emailController,
              title: "email".tr,
              enable: true,
              readOnly: true,
              textInputType: TextInputType.emailAddress,
              // validator: (value) => Validator.emailValidation(value),
            ),
            SizedBox(height: 24.h),
            TitleDefaultTextField(
              focusNode: controller.addressFocusNode,
              controller: controller.addressController,
              title: "Địa chỉ".tr,
              hintText: "Nhập địa chỉ của bạn".tr,
              textInputType: TextInputType.text,
              onChanged: (value) {
                controller.onSearchLocation(value);
              },
              suffix: Icon(Icons.close),
              onTabSuffix: () {
                controller.addressController.clear();

                controller.showListSuggestion.value = false;
                controller.listLocation.clear();
              },
            ),

            if (controller.listLocation.isNotEmpty &&
                controller.showListSuggestion.value)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: AppColors.grayscaleColor40,
                    width: 1.w,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4.h,
                  children: [
                    ...controller.listLocation.map(
                      (e) => GestureDetector(
                        onTap: () {
                          controller.onSelectLocation(e);
                        },
                        child: ItemLocation(
                          newValue: e.fullNewAddress,
                          oldValue: e.fullAddress,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
