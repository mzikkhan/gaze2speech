// ignore_for_file: depend_on_referenced_packages

// import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:appointment_app/utils/config.dart';

class DioProvider {
  // Login function
  Future<dynamic> login(String email, String password) async {
    try {
      var res = await Dio().post("http://${Config.hostUrl}:5559/api/user/login",
          data: {'email': email, 'password': password});
      print(res);
      if (res.statusCode == 200 && res.data != '') {
        if (res.data['success']) {
          final SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('email', res.data['data']['email']);
          await prefs.setString('name', res.data['data']['name']);
          await prefs.setInt('number', res.data['data']['number']);
          await prefs.setString('id', res.data['data']['id']);
        }
        return res;
      }
    } catch (error) {
      return error;
    }
  }

  // Register new user
  Future<dynamic> registerUser(
      String name, String email, String number, String password) async {
    try {
      var newUser = await Dio()
          .post("http://${Config.hostUrl}:5559/api/user/signup", data: {
        'name': name,
        'email': email,
        'number': number,
        'password': password,
      });
      return newUser;
    } catch (err) {
      return err;
    }
  }

  // Upload video
  Future<dynamic> uploadVideo(XFile file, String email) async {
    try {
      Dio dio = Dio();

      FormData formData = FormData.fromMap({
        'video': await MultipartFile.fromFile(file.path, filename: 'video.mp4'),
        'email': email,
      });
      var response = await dio.post(
        "http://${Config.hostUrl}:5559/api/user/uploadVideo",
        data: formData,
        options: Options(
          headers: {
            "Content-Type": "multipart/form-data",
          },
        ),
      );
      return response.data;
    } catch (err) {
      return err;
    }
  }

  // Upload image
  Future<dynamic> uploadImage(String image, String character) async {
    try {
      Dio dio = Dio();
      var response = await dio.post(
          "http://${Config.hostUrl}:5559/api/user/uploadImage",
          data: {'image': image, 'character': character});
      return response.data;
    } catch (err) {
      return err;
    }
  }
}
