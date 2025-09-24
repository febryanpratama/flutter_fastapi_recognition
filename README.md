# 📱 face_stream_app

Flutter app untuk **face recognition streaming** yang terhubung ke backend **FastAPI** (`fastapi_recognize`).  
Aplikasi ini menggunakan **camera + provider state management** untuk melakukan:
- Streaming wajah secara otomatis (setiap beberapa detik).
- Validasi wajah ke backend.
- Mendaftarkan wajah baru jika tidak dikenali.

---

## 🚀 Requirements

Sebelum menjalankan project ini, pastikan sudah ter-install:

- [Flutter 3.x](https://docs.flutter.dev/get-started/install)  
- [Android Studio](https://developer.android.com/studio) atau [IntelliJ IDEA](https://www.jetbrains.com/idea/)  
- [Xcode](https://developer.apple.com/xcode/) (opsional untuk iOS)  
- Android Emulator / iOS Simulator / Perangkat fisik  
- Backend FastAPI: [base_face_recog](../base_face_recog)

---

## ⚙️ Setup Backend (FastAPI)

1. Gunakan backend dari repo `fastapi_recognize`:  
   [[https://github.com/febryanpratama/base_face_recog.git](https://github.com/febryanpratama/fastapi_recognize.git)]

2. Lakukan instalasi sesuai arahan di `README.md` pada repo tersebut.

---

## 📱 Setup Frontend (Flutter)

1. Clone project ini:
   ```bash
   git clone https://github.com/username/face_stream_app.git
   cd face_stream_app
   flutter pub get
   flutter run
   ```
