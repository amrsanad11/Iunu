import 'package:iunu/apilinks.dart';
import 'package:iunu/core/class/crud.dart';

class MainImageData {
  Crud crud;
  MainImageData(this.crud);

  getMainImage() async {
    var response = await crud.getData(AppLink.mainImage);
    return response.fold((l) => l, (r) => r);
  }
}
