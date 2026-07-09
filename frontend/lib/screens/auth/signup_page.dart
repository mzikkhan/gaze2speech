// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:appointment_app/utils/config.dart';
import 'package:appointment_app/utils/text.dart';
import 'package:flutter/material.dart';
import 'package:appointment_app/components/button.dart';
import 'package:appointment_app/models/auth_model.dart';
import 'package:appointment_app/providers/dio_provider.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({Key? key}) : super(key: key);

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _pass1Controller = TextEditingController();
  final _pass2Controller = TextEditingController();
  bool obscurePass = true;
  bool obscurePass2 = true;

  @override
  Widget build(BuildContext context) {
    Config().init(context);
    return Scaffold(
        body: SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 70,
          ),
          Center(
            child: Image.asset(
              'assets/icons/eye.png', // Adjust the path based on your project structure
              width: 100, // Adjust width as needed
              height: 100, // Adjust height as needed
            ),
          ),
          SizedBox(
            height: 15,
          ),
          Center(
            child: Text(
              'Gaze2Speech',
              style: TextStyle(color: Config.primaryColor, fontSize: 50),
            ),
          ),
          SizedBox(
            height: 50,
          ),
          Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _nameController,
                    keyboardType: TextInputType.text,
                    cursorColor: Config.primaryColor,
                    decoration: const InputDecoration(
                      hintText: 'Name',
                      labelText: 'Name',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.person_outlined),
                      prefixIconColor: Config.primaryColor,
                    ),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TextFormField(
                    controller: _numberController,
                    keyboardType: TextInputType.number,
                    cursorColor: Config.primaryColor,
                    decoration: const InputDecoration(
                      hintText: 'Phone Number',
                      labelText: 'Phone Number',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.call),
                      prefixIconColor: Config.primaryColor,
                    ),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    cursorColor: Config.primaryColor,
                    decoration: const InputDecoration(
                      hintText: 'Email Address',
                      labelText: 'Email',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.email_outlined),
                      prefixIconColor: Config.primaryColor,
                    ),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TextFormField(
                    controller: _pass1Controller,
                    keyboardType: TextInputType.visiblePassword,
                    cursorColor: Config.primaryColor,
                    obscureText: obscurePass,
                    decoration: InputDecoration(
                        hintText: 'Password',
                        labelText: 'Password',
                        alignLabelWithHint: true,
                        prefixIcon: const Icon(Icons.lock_outline),
                        prefixIconColor: Config.primaryColor,
                        suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePass = !obscurePass;
                              });
                            },
                            icon: obscurePass
                                ? const Icon(
                                    Icons.visibility_off_outlined,
                                    color: Colors.black38,
                                  )
                                : const Icon(
                                    Icons.visibility_outlined,
                                    color: Config.primaryColor,
                                  ))),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  TextFormField(
                    controller: _pass2Controller,
                    keyboardType: TextInputType.visiblePassword,
                    cursorColor: Config.primaryColor,
                    obscureText: obscurePass2,
                    decoration: InputDecoration(
                        hintText: 'Confirm Password',
                        labelText: 'Confirm Password',
                        alignLabelWithHint: true,
                        prefixIcon: const Icon(Icons.lock_outline),
                        prefixIconColor: Config.primaryColor,
                        suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePass2 = !obscurePass2;
                              });
                            },
                            icon: obscurePass2
                                ? const Icon(
                                    Icons.visibility_off_outlined,
                                    color: Colors.black38,
                                  )
                                : const Icon(
                                    Icons.visibility_outlined,
                                    color: Config.primaryColor,
                                  ))),
                  ),
                  SizedBox(
                    height: 25,
                  ),
                  Consumer<AuthModel>(
                    builder: (context, auth, child) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: Button(
                          width: 240,
                          title: 'Register',
                          onPressed: () async {
                            try {
                              if (_pass1Controller.text != '' &&
                                  _pass2Controller != '' &&
                                  _nameController != '' &&
                                  _emailController != '') {
                                if (_pass1Controller.text ==
                                    _pass2Controller.text) {
                                  final res = await DioProvider().registerUser(
                                      _nameController.text,
                                      _emailController.text,
                                      _numberController.text,
                                      _pass1Controller.text);
                                  if (res.data['success']) {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(context, "signup");
                                    Fluttertoast.showToast(
                                        msg: "Please verify mail for login.",
                                        toastLength: Toast.LENGTH_SHORT,
                                        gravity: ToastGravity.SNACKBAR,
                                        timeInSecForIosWeb: 1,
                                        backgroundColor: Colors.grey,
                                        textColor: Colors.white,
                                        fontSize: 16.0);
                                  } else {
                                    Navigator.pop(context);
                                    Navigator.pushNamed(context, "signup");
                                    Fluttertoast.showToast(
                                        msg: res.data["message"],
                                        toastLength: Toast.LENGTH_SHORT,
                                        gravity: ToastGravity.SNACKBAR,
                                        timeInSecForIosWeb: 1,
                                        backgroundColor: Colors.grey,
                                        textColor: Colors.white,
                                        fontSize: 16.0);
                                  }
                                } else {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(context, "signup");
                                  Fluttertoast.showToast(
                                      msg:
                                          "Passwords do not match! Please try again",
                                      toastLength: Toast.LENGTH_SHORT,
                                      gravity: ToastGravity.SNACKBAR,
                                      timeInSecForIosWeb: 1,
                                      backgroundColor: Colors.grey,
                                      textColor: Colors.white,
                                      fontSize: 16.0);
                                }
                              } else {
                                Fluttertoast.showToast(
                                    msg: "Please fill in all the fields.",
                                    toastLength: Toast.LENGTH_SHORT,
                                    gravity: ToastGravity.SNACKBAR,
                                    timeInSecForIosWeb: 1,
                                    backgroundColor: Colors.grey,
                                    textColor: Colors.white,
                                    fontSize: 16.0);
                              }
                            } catch (e) {
                              Fluttertoast.showToast(
                                msg: "Server down. Please try again later.",
                                toastLength: Toast.LENGTH_SHORT,
                                gravity: ToastGravity.BOTTOM,
                              );
                            }
                          },
                          disable: false,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Config.spaceSmall,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                AppText.enText['registered_text']!,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.normal,
                  color: Colors.grey.shade500,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, "login");
                },
                child: Text(
                  ' Sign in',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Config.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ));
  }
}
