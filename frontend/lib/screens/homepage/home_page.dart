import 'package:appointment_app/main_layout.dart';
import 'package:appointment_app/utils/config.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:appointment_app/components/my_appbar.dart';
import 'package:appointment_app/providers/dio_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:fluttertoast/fluttertoast.dart';
// import 'package:file_picker/file_picker.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Get user_id to insert booking date and time into database
  Map<String, dynamic> user = {"user_email": "Anonymous"};
  late String _videoPath = ''; // Initialize _videoPath
  late String _translatedText = ''; // Initialize Translated Character
  bool _isLoading = false;
  Widget? _imageWidget;
  Widget? _dislike;
  late String _image = '';
  late XFile videoX;
  final _translatedTextController = TextEditingController();

  void playBase64Audio(String base64Audio) async {
    final audioPlayer = AudioPlayer();
    Uint8List bytes = base64Decode(base64Audio);

    await audioPlayer.play(BytesSource(bytes));
  }

  Future<void> getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String user_email = prefs.getString('email') ?? '';
    setState(() {
      user = {
        "user_email": user_email,
      };
    });
  }

  @override
  void initState() {
    getToken();
    super.initState();
  }

  // late String _imagePath;
  final _tokenTextController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _tokenTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String email = user['user_email'].toString();
    return Scaffold(
      appBar: MyAppBar(
        appTitle: 'Home',
        icon: FaIcon(
          Icons.arrow_back_ios,
          color: Config.primaryColor,
        ),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(Config.primaryColor),
              ),
            )
          : SingleChildScrollView(
              child: Center(
                child: Card(
                  color:
                      Color.fromARGB(255, 137, 62, 227), // Light purple color
                  elevation: 5,
                  margin: EdgeInsets.all(15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                        // mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Translate Gaze',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Step 1:',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 20),
                          Icon(
                            Icons.remove_red_eye_outlined,
                            size: 40,
                            color: Colors.blue, // Adjust color as needed
                          ),
                          SizedBox(height: 20),
                          Text(
                            "File: ",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            _videoPath.isNotEmpty
                                ? '$_videoPath'
                                : 'Not selected',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 10),
                          MaterialButton(
                            color: Color.fromARGB(255, 44, 160, 227),
                            child: Text(
                              "Select Video",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () async {
                              var source = ImageSource.gallery;
                              XFile? video =
                                  await _picker.pickVideo(source: source);
                              if (video != null) {
                                // Check if the selected file has a ".mp4" extension
                                print(video.path);
                                if (video.path.endsWith('.mp4')) {
                                  setState(() {
                                    try {
                                      videoX = video;
                                      _videoPath = video.path;
                                      print(_videoPath);
                                    } catch (e) {
                                      _videoPath = "Failed to get video: $e";
                                    }
                                  });
                                } else {
                                  _videoPath =
                                      "Only .mp4 files can be selected";
                                }
                              }
                            },
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Step 2:',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 20),
                          Icon(
                            Icons.cloud_upload_outlined,
                            size: 40,
                            color: Colors.blue, // Adjust color as needed
                          ),
                          SizedBox(height: 20),
                          MaterialButton(
                            color: Color.fromARGB(255, 44, 160, 227),
                            child: Text(
                              "Upload",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () async {
                              try {
                                if (_videoPath.isNotEmpty) {
                                  setState(() {
                                    _isLoading = true;
                                  });
                                  var response = await DioProvider()
                                      .uploadVideo(videoX, email);
                                  // print(response);
                                  playBase64Audio(response['audio']);
                                  if (response['letter'] != null) {
                                    setState(() {
                                      _isLoading = false;
                                      try {
                                        _translatedText = response['letter'];
                                      } catch (e) {
                                        Fluttertoast.showToast(
                                          msg: "Failed to get letter: $e",
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                        );
                                      }
                                    });
                                  }
                                  if (response['image'] != null) {
                                    setState(() {
                                      // _isLoading = false;
                                      try {
                                        // Decode the base64-encoded image data
                                        _image = response['image'];
                                        Uint8List bytes = base64Decode(_image);
                                        // Create a widget to display the image
                                        _imageWidget = Image.memory(bytes);
                                      } catch (e) {
                                        Fluttertoast.showToast(
                                          msg: "Failed to get image: $e",
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                        );
                                      }
                                    });
                                  }
                                } else {
                                  Fluttertoast.showToast(
                                    msg: "No video selected",
                                    toastLength: Toast.LENGTH_SHORT,
                                    gravity: ToastGravity.BOTTOM,
                                  );
                                }
                              } catch (e) {
                                setState(() {
                                  _isLoading = false;
                                });
                                Fluttertoast.showToast(
                                  msg:
                                      "Failed to upload video. Please record again.",
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                );
                              }
                            },
                          ),
                          SizedBox(height: 20),
                          Text(
                            _translatedText.isNotEmpty
                                ? 'You said: $_translatedText'
                                : '',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(
                              height:
                                  20), // Add some space between the text and the image
                          // Show the image received from the API
                          _imageWidget != null ? _imageWidget! : Container(),
                          SizedBox(height: 20),
                          // If image comes, show two buttons
                          _imageWidget == null
                              ? Container()
                              : Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          try {
                                            var res = await DioProvider()
                                                .uploadImage(
                                                    _image, _translatedText);
                                            if (res['success'] == true) {
                                              setState(() {
                                                // _isLoading = false;
                                                try {
                                                  Fluttertoast.showToast(
                                                    msg:
                                                        "Successfully uploaded image :)",
                                                    toastLength:
                                                        Toast.LENGTH_SHORT,
                                                    gravity:
                                                        ToastGravity.BOTTOM,
                                                  );
                                                  Navigator.pushReplacement(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          MainLayout(), // Replace with your current page widget
                                                    ),
                                                  );
                                                } catch (e) {
                                                  Fluttertoast.showToast(
                                                    msg:
                                                        "Failed to upload image :(",
                                                    toastLength:
                                                        Toast.LENGTH_SHORT,
                                                    gravity:
                                                        ToastGravity.BOTTOM,
                                                  );
                                                }
                                              });
                                            }
                                          } catch (e) {
                                            Fluttertoast.showToast(
                                              msg:
                                                  "Failed to upload image. Please record again.",
                                              toastLength: Toast.LENGTH_SHORT,
                                              gravity: ToastGravity.BOTTOM,
                                            );
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          primary:
                                              Color.fromARGB(255, 44, 160, 227),
                                        ),
                                        child: Text('Like'),
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            _dislike = Container();
                                          });
                                        },
                                        style: ElevatedButton.styleFrom(
                                          primary:
                                              Color.fromARGB(255, 48, 18, 124),
                                        ),
                                        child: Text('Dislike'),
                                      ),
                                    ),
                                  ],
                                ),
                          SizedBox(
                            height: 20,
                          ),
                          _dislike == null
                              ? Container()
                              : TextFormField(
                                  controller: _translatedTextController,
                                  keyboardType: TextInputType.text,
                                  cursorColor: Config.primaryColor,
                                  decoration: InputDecoration(
                                    hintText: 'Character',
                                    labelText: 'Correct Character',
                                    alignLabelWithHint: true,
                                    prefixIcon: Icon(Icons.abc),
                                    prefixIconColor: Config.primaryColor,
                                    filled: true,
                                    fillColor: Colors
                                        .white, // Set the background color to white
                                  ),
                                ),
                          SizedBox(
                            height: 20,
                          ),
                          _dislike == null
                              ? Container()
                              : ElevatedButton(
                                  onPressed: () async {
                                    try {
                                      var res = await DioProvider().uploadImage(
                                          _image,
                                          _translatedTextController.text);
                                      if (res['success'] == true) {
                                        setState(() {
                                          // _isLoading = false;
                                          try {
                                            Fluttertoast.showToast(
                                              msg:
                                                  "Successfully uploaded image :)",
                                              toastLength: Toast.LENGTH_SHORT,
                                              gravity: ToastGravity.BOTTOM,
                                            );
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    MainLayout(), // Replace with your current page widget
                                              ),
                                            );
                                          } catch (e) {
                                            Fluttertoast.showToast(
                                              msg: "Failed to upload image :(",
                                              toastLength: Toast.LENGTH_SHORT,
                                              gravity: ToastGravity.BOTTOM,
                                            );
                                          }
                                        });
                                      }
                                    } catch (e) {
                                      Fluttertoast.showToast(
                                        msg:
                                            "Failed to upload image. Please record again.",
                                        toastLength: Toast.LENGTH_SHORT,
                                        gravity: ToastGravity.BOTTOM,
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    primary: Color.fromARGB(255, 56, 102, 151),
                                  ),
                                  child: Text('Submit'),
                                ),
                          SizedBox(
                            height: 20,
                          ),
                        ]),
                  ),
                ),
              ),
            ),
    );
  }
}
