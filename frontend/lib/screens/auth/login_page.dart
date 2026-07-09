// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:appointment_app/utils/config.dart';
import 'package:appointment_app/utils/text.dart';
import 'package:flutter/material.dart';
import 'package:appointment_app/components/button.dart';
import 'package:appointment_app/main.dart';
import 'package:appointment_app/models/auth_model.dart';
import 'package:appointment_app/providers/dio_provider.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool obscurePass = true;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    Config().init(context);
    return Scaffold(
        body: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(Config.primaryColor),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 150,
                    ),
                    Center(
                      child: Image.asset(
                        'assets/icons/eye.png', // Adjust the path based on your project structure
                        width: 100, // Adjust width as needed
                        height: 100, // Adjust height as needed
                      ),
                    ),
                    Center(
                      child: Text(
                        'Gaze2Speech',
                        style:
                            TextStyle(color: Config.primaryColor, fontSize: 50),
                      ),
                    ),
                    SizedBox(
                      height: 40,
                    ),
                    Form(
                      key: _formKey,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 15),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Config.spaceSmall,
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
                            Config.spaceSmall,
                            TextFormField(
                              controller: _passController,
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
                            Config.spaceMedium,
                            Consumer<AuthModel>(
                              builder: (context, auth, child) {
                                return Button(
                                  width: 220,
                                  title: 'Login',
                                  onPressed: () async {
                                    try {
                                      setState(() {
                                        _isLoading = true;
                                      });
                                      final res = await DioProvider().login(
                                          _emailController.text,
                                          _passController.text);
                                      if (res.data['success']) {
                                        auth.loginSuccess();
                                        MyApp.navigatorKey.currentState!
                                            .pushNamed('main');
                                      } else {
                                        MyApp.navigatorKey.currentState!
                                            .pushNamed('login');
                                        Fluttertoast.showToast(
                                            msg: res.data['message'],
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.SNACKBAR,
                                            timeInSecForIosWeb: 1,
                                            backgroundColor: Colors.grey,
                                            textColor: Colors.white,
                                            fontSize: 16.0);
                                      }
                                      setState(() {
                                        _isLoading = false;
                                      });
                                    } catch (e) {
                                      setState(() {
                                        _isLoading = false;
                                      });
                                      Fluttertoast.showToast(
                                        msg:
                                            "Server down. Please try again later.",
                                        toastLength: Toast.LENGTH_SHORT,
                                        gravity: ToastGravity.BOTTOM,
                                      );
                                    }
                                  },
                                  disable: false,
                                );
                              },
                            ),
                            // Center(
                            //   child: TextButton(
                            //     onPressed: () {},
                            //     child: Text(
                            //       'Forgot password?',
                            //       style: const TextStyle(
                            //         fontSize: 16,
                            //         fontWeight: FontWeight.bold,
                            //         color: Colors.grey,
                            //       ),
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                    ),
                    Config.spaceSmall,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          AppText.enText['signUp_text']!,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.normal,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, "signup");
                          },
                          child: Text(
                            ' Sign Up',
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
