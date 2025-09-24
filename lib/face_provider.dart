import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class FaceProvider extends ChangeNotifier {
  bool isLoading = false;
  String? recognizedName;
  String? apiMessage; // 👈 ini untuk menampung pesan dari API

  // hit endpoint /stream
  Future<void> sendFrame(String base64Image) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(
          "http://10.0.2.2:8000/stream",
        ), // pastikan port sesuai FastAPI
        body: {"frame_base64": base64Image},
      );

      final data = jsonDecode(response.body);

      if (data["status"] == true && data["data"] != null) {
        final name = data["data"]["name"];
        apiMessage = "${data["message"]}: $name"; // gabung message + nama
        recognizedName = name;
      } else {
        apiMessage = data["message"]; // langsung ambil pesan error
        recognizedName = null;
      }
    } catch (e) {
      apiMessage = "Error koneksi: $e";
      recognizedName = null;
    }

    isLoading = false;
    notifyListeners();
  }

  // hit endpoint /capture
  Future<Map<String, dynamic>> registerFace(
    String name,
    String base64Image,
  ) async {
    isLoading = true;
    notifyListeners();

    try {
      final request = http.MultipartRequest(
        "POST",
        Uri.parse("http://10.0.2.2:8000/capture"),
      );
      request.fields["name"] = name;
      request.files.add(
        http.MultipartFile.fromBytes(
          "file",
          base64Decode(base64Image),
          filename: "face.jpg",
        ),
      );

      final response = await request.send();
      final respStr = await response.stream.bytesToString();
      final data = jsonDecode(respStr);

      return data;
    } catch (e) {
      return {
        "status": false,
        "message": "Gagal daftar wajah: $e",
        "data": null,
      };
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
