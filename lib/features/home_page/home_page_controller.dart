import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:toolkit/models/features.dart';
import 'package:toolkit/models/emi.dart';
import 'package:toolkit/models/retailer.dart';
import 'package:http/http.dart' as http;


import 'package:shared_preferences/shared_preferences.dart';

import '../../models/emi.dart';
import '../../models/features.dart';
import '../../models/retailer.dart';

class HomePageController extends GetxController {
  Rx<Features?> features = Rx<Features?>(null);
  Rx<EMI?> emi = Rx<EMI?>(null);
  Rx<Retailer?> retailer = Rx<Retailer?>(null);
  RxBool isKiosk =true.obs;
  RxString userId = "pranav/1BsF11LTiaPu8jQIzDHa".obs;
  RxString unlockCode = "ABC123".obs;



  @override
  void onInit() {
    super.onInit();
    _getUserId();


    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }


  _getUserId()
  async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    if(prefs.getString("userId")!=null)
    {
      userId.value = prefs.getString("userId")!;
      print("User Loaded ${prefs.getString("userId")!}");
      loadData();

    }
  }

void hideSystemUI()
{ SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);}











  void pushUnlockMode(){}





  Future<void> loadData() async {

    String apiurl = "https://keygenration-default-rtdb.firebaseio.com/users/$userId.json";
    final request = await http.get(
       Uri.parse(apiurl)
    );
    if(request.statusCode ==200)
      {
        print("Loading data");
        print(request.body);
        Map<String,dynamic> data= jsonDecode(request.body);
        emi.value = EMI.fromJson(data["emi"]);
        features.value = Features.fromJson(data['features']);
        retailer.value = Retailer.fromJson(data["retailer"]);
      }

  }



  @override
  void onClose() {

    super.onClose();
  }
}
