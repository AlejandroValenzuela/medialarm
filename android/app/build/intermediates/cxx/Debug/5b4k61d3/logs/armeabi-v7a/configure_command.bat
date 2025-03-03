@echo off
"C:\\Users\\felip\\AppData\\Local\\Android\\sdk\\cmake\\3.22.1\\bin\\cmake.exe" ^
  "-HC:\\Users\\felip\\Downloads\\flutter_windows_3.27.4-stable\\flutter\\packages\\flutter_tools\\gradle\\src\\main\\groovy" ^
  "-DCMAKE_SYSTEM_NAME=Android" ^
  "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON" ^
  "-DCMAKE_SYSTEM_VERSION=21" ^
  "-DANDROID_PLATFORM=android-21" ^
  "-DANDROID_ABI=armeabi-v7a" ^
  "-DCMAKE_ANDROID_ARCH_ABI=armeabi-v7a" ^
  "-DANDROID_NDK=C:\\Users\\felip\\AppData\\Local\\Android\\sdk\\ndk\\21.4.7075529" ^
  "-DCMAKE_ANDROID_NDK=C:\\Users\\felip\\AppData\\Local\\Android\\sdk\\ndk\\21.4.7075529" ^
  "-DCMAKE_TOOLCHAIN_FILE=C:\\Users\\felip\\AppData\\Local\\Android\\sdk\\ndk\\21.4.7075529\\build\\cmake\\android.toolchain.cmake" ^
  "-DCMAKE_MAKE_PROGRAM=C:\\Users\\felip\\AppData\\Local\\Android\\sdk\\cmake\\3.22.1\\bin\\ninja.exe" ^
  "-DCMAKE_LIBRARY_OUTPUT_DIRECTORY=C:\\flutterproyect\\medialarm funcionando v3 - copia\\flutter_medialarmv2\\android\\app\\build\\intermediates\\cxx\\Debug\\5b4k61d3\\obj\\armeabi-v7a" ^
  "-DCMAKE_RUNTIME_OUTPUT_DIRECTORY=C:\\flutterproyect\\medialarm funcionando v3 - copia\\flutter_medialarmv2\\android\\app\\build\\intermediates\\cxx\\Debug\\5b4k61d3\\obj\\armeabi-v7a" ^
  "-DCMAKE_BUILD_TYPE=Debug" ^
  "-BC:\\flutterproyect\\medialarm funcionando v3 - copia\\flutter_medialarmv2\\android\\app\\.cxx\\Debug\\5b4k61d3\\armeabi-v7a" ^
  -GNinja ^
  -Wno-dev ^
  --no-warn-unused-cli
