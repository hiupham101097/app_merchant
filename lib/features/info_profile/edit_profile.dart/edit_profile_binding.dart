import 'package:get/get.dart';
import 'package:merchant/features/info_profile/edit_profile.dart/edit_profile_controller.dart';

class EditProfileStoreBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditProfileStoreController>(() => EditProfileStoreController());
  }
}
