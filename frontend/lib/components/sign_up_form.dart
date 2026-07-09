// ignore_for_file: prefer_const_constructors, depend_on_referenced_packages, unused_import

// Importing necessary libraries
import 'package:appointment_app/components/button.dart';
import 'package:appointment_app/main.dart';
import 'package:appointment_app/models/auth_model.dart';
import 'package:appointment_app/providers/dio_provider.dart';
import 'package:appointment_app/utils/config.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

// This class is used to gelp register a new user
class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _pass1Controller = TextEditingController();
  final _pass2Controller = TextEditingController();
  bool obscurePass = true;
  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: SingleChildScrollView(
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
                obscureText: obscurePass,
                decoration: InputDecoration(
                    hintText: 'Confirm Password',
                    labelText: 'Confirm Password',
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
                        if (_pass1Controller.text != '' &&
                            _pass2Controller != '' &&
                            _nameController != '' &&
                            _emailController != '') {
                          if (_pass1Controller.text == _pass2Controller.text) {
                            final res = await DioProvider().registerUser(
                                _nameController.text,
                                _emailController.text,
                                _numberController.text,
                                _pass1Controller.text);
                            if (res.data['success']) {
                              Navigator.pop(context);
                              Navigator.pushNamed(context, "/");
                              Fluttertoast.showToast(
                                  msg: "Please verify mail for login.",
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.SNACKBAR,
                                  timeInSecForIosWeb: 1,
                                  backgroundColor: Colors.red,
                                  textColor: Colors.white,
                                  fontSize: 16.0);
                            } else {
                              Navigator.pop(context);
                              Navigator.pushNamed(context, "/");
                              Fluttertoast.showToast(
                                  msg: res.data["message"],
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.SNACKBAR,
                                  timeInSecForIosWeb: 1,
                                  backgroundColor: Colors.red,
                                  textColor: Colors.white,
                                  fontSize: 16.0);
                            }
                          } else {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, "/");
                            Fluttertoast.showToast(
                                msg: "Passwords do not match! Please try again",
                                toastLength: Toast.LENGTH_SHORT,
                                gravity: ToastGravity.SNACKBAR,
                                timeInSecForIosWeb: 1,
                                backgroundColor: Colors.red,
                                textColor: Colors.white,
                                fontSize: 16.0);
                          }
                        } else {
                          Fluttertoast.showToast(
                              msg: "Please fill in all the fields.",
                              toastLength: Toast.LENGTH_SHORT,
                              gravity: ToastGravity.SNACKBAR,
                              timeInSecForIosWeb: 1,
                              backgroundColor: Colors.red,
                              textColor: Colors.white,
                              fontSize: 16.0);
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
    );
  }
}
