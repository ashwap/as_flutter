import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
        home: const StudentLoginPage(),


    );
  }
}

class StudentLoginPage extends StatefulWidget {
  const StudentLoginPage({super.key});

  @override
  State<StudentLoginPage> createState() => _StudentLoginPageState();
}

class _StudentLoginPageState extends State<StudentLoginPage> {

  File? selectedImage;
  String? extractId;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        selectedImage = File(picked.path);
      });
      readId(selectedImage!);
    }
  }

  Future<void> readId(File image) async {
    final inputImage = InputImage.fromFile(image);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);

    String allText = recognizedText.text;


    RegExp regExp = RegExp(r'\b\d{9}\b');
    Match? match = regExp.firstMatch(allText);


    setState(() {
      extractId = match != null ? match.group(0) : "ما لقيت رقم";
    });

    textRecognizer.close();

  }

  void _register() {


    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("تم تسجيل:  , $extractId")),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("تسجيل جديد")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(height: 20),
            selectedImage != null
                ? Image.file(selectedImage!, height: 150)
                : Text("ارفق الجدول"),
            ElevatedButton(
              onPressed: pickImage,
              child: Text("ارفع صورة"),
            ),
            SizedBox(height: 20),
            extractId != null
                ? Text("الرقم المستخرج: $extractId")
                : Container(),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _register,
              child: Text("تسجيل"),
            ),
          ],
        ),
      ),
    );
  }
}

