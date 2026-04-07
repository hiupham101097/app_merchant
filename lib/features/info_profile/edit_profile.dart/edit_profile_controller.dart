import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import 'package:merchant/domain/client/api_client.dart';
import 'package:merchant/domain/data/models/location_model.dart';
import 'package:merchant/domain/data/models/store_model.dart';
import 'package:merchant/domain/database/store_db.dart';
import 'package:merchant/utils/app_util.dart';
import 'package:merchant/utils/dialog_util.dart';
import 'package:merchant/utils/error_util.dart';
import 'package:merchant/features/auth/info_store/model/register_request.dart';

class EditProfileStoreController extends GetxController {
  final ApiClient client = ApiClient();

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  final nameFocusNode = FocusNode();
  final emailFocusNode = FocusNode();
  final phoneFocusNode = FocusNode();
  final addressFocusNode = FocusNode();

  final selectedLocation = Rx<ModelLocation?>(null);

  final store = StoreModel().obs;
  final listLocation = <ModelLocation>[].obs;

  final validate = false.obs;
  final showListSuggestion = false.obs;

  Timer? debounce;

  @override
  void onInit() {
    super.onInit();

    store.value = Get.arguments;

    nameController.text = store.value.name ?? '';
    emailController.text = store.value.ownerEmail ?? '';
    phoneController.text = store.value.phone ?? '';
    addressController.text = store.value.location ?? '';

    /// listener
    nameController.addListener(_validateForm);
    addressController.addListener(_validateForm);

    /// ✅ gọi ngay để enable nút từ đầu
    _validateForm();

    addressFocusNode.addListener(() {
      if (!addressFocusNode.hasFocus) {
        showListSuggestion.value = false;
      }
    });
  }

  void _validateForm() {
    validate.value =
        nameController.text.isNotEmpty && addressController.text.isNotEmpty;
  }

  void onSearchLocation(String search) {
    if (debounce?.isActive ?? false) debounce!.cancel();

    /// nếu clear text → ẩn luôn
    if (search.isEmpty) {
      showListSuggestion.value = false;
      listLocation.clear();
      return;
    }

    debounce = Timer(const Duration(milliseconds: 500), () {
      fetchLocation(search);
    });
  }

  Future<void> fetchLocation(String search) async {
    if (search.isEmpty) return;

    EasyLoading.show();

    await client
        .fetchListLocation(search: search)
        .then((response) {
          EasyLoading.dismiss();

          if (response.data != null && response.data is List) {
            final data =
                (response.data as List)
                    .map(
                      (e) => ModelLocation.fromJson(e as Map<String, dynamic>),
                    )
                    .toList();

            listLocation.assignAll(data);

            /// chỉ show khi có data
            showListSuggestion.value = data.isNotEmpty;
          } else {
            showListSuggestion.value = false;
            listLocation.clear();
            DialogUtil.showErrorMessage(response.data["resultApi"]);
          }
        })
        .catchError((error, trace) {
          EasyLoading.dismiss();
          showListSuggestion.value = false;
          ErrorUtil.catchError(error, trace);
        });
  }

  void onSelectLocation(ModelLocation location) {
    selectedLocation.value = location;

    addressController.text = location.fullNewAddress;

    showListSuggestion.value = false;

    listLocation.clear();
    _validateForm();
  }

  Future<void> onSave() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    EasyLoading.show();

    try {
      final request = RegisterStoreRequest(
        name: nameController.text,
        slug: AppUtil.generateSlug(nameController.text),

        /// giữ nguyên dữ liệu cũ
        imageFile: store.value.imageUrlMap,
        location: store.value.location,
        province: store.value.province,
        district: store.value.district,
        commune: store.value.commune,
        street: store.value.street,
        lat: store.value.lat,
        lng: store.value.lng,

        /// update email
        ownerEmail: emailController.text,
      );

      final formData = await request.toFormData();

      final response = await client.updateStore(
        formData: formData,
        idStore: store.value.id,
      );

      EasyLoading.dismiss();

      if (response.statusCode == 200) {
        final newStore = StoreModel.fromJson(
          response.data["resultApi"]['data'],
        );

        await StoreDB().save(newStore);

        Get.back(result: true);
      }
    } catch (error, trace) {
      EasyLoading.dismiss();
      ErrorUtil.catchError(error, trace);
    }
  }

  @override
  void onClose() {
    debounce?.cancel();

    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();

    nameFocusNode.dispose();
    emailFocusNode.dispose();
    phoneFocusNode.dispose();
    addressFocusNode.dispose();

    super.onClose();
  }
}
