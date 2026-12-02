# NEXORA GAMING — APK Build Guide (Hindi)

## इस ZIP की स्थिति
- यह Flutter Android प्रोजेक्ट है।
- Firebase अभी बंद है (`AppConstants.useFirebaseBackend = false`), इसलिए ऐप demo/local mode में चल सकता है।
- Demo login असली अकाउंट नहीं बनाता; demo डेटा ऐप बंद होने पर reset हो सकता है।
- Firebase Flutter के मौजूदा Android prerequisites के अनुरूप `minSdk` 24 किया गया है।
- इस ZIP में `gradle-wrapper.jar` नहीं है; Flutter SDK से Android scaffolding generate करना होगा।
- इस वातावरण में Flutter/Dart SDK उपलब्ध नहीं था, इसलिए `flutter analyze`, tests या APK build run/verify नहीं किए गए हैं।

## PC / Laptop पर build
1. Flutter SDK और Android Studio/Android SDK install करें।
2. ZIP extract करें।
3. Terminal में `nexora_gaming` folder खोलें।
4. चलाएँ:

```bash
flutter doctor
flutter create . --platforms=android --org com.nexora.gaming --project-name nexora_gaming
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

5. APK यहाँ बनेगी: `build/app/outputs/flutter-apk/app-debug.apk`

## Firebase
अभी Firebase की जरूरत नहीं है demo APK बनाने के लिए। Real login, cloud sync और online community चाहिए तो Firebase Console में project बनाकर Firebase CLI और FlutterFire CLI से `flutterfire configure` चलाएँ। उसके बाद ही `useFirebaseBackend` को true करें—अभी true न करें, क्योंकि `firebase_options.dart` में placeholder values हैं और कई backend paths अभी TODO/demo हैं।

Official setup: https://firebase.google.com/docs/flutter/setup
