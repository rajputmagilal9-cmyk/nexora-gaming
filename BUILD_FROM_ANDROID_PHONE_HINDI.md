# Android मोबाइल + Termux से Nexora Gaming APK बनाना

फोन पर पूरा Android SDK/Gradle सेटअप करना बहुत भारी और अस्थिर हो सकता है। इसलिए यह प्रोजेक्ट GitHub Actions के cloud build से APK बनाएगा; आप केवल Android मोबाइल और Termux इस्तेमाल कर सकते हैं।

## 1. GitHub अकाउंट और repository
1. https://github.com पर अकाउंट बनाएं/लॉगिन करें।
2. New repository बनाएं, नाम `nexora-gaming` रखें और Private चुन सकते हैं।
3. इस ZIP को फोन में extract करें। फ़ोल्डर के अंदर `pubspec.yaml` होना चाहिए।
4. GitHub repository में **Add file → Upload files** से पूरे प्रोजेक्ट की फाइलें अपलोड करें। ध्यान दें: `nexora_gaming` नाम का बाहरी फ़ोल्डर नहीं, उसके अंदर की फाइलें repository के root में जानी चाहिए। `.github/workflows/android-apk.yml` भी अपलोड होना चाहिए।
5. Commit changes दबाएं।

## 2. Cloud build चलाएं
1. GitHub repository खोलें → Actions tab।
2. बाईं ओर `Build Nexora Gaming APK` चुनें।
3. `Run workflow` → `Run workflow` दबाएं।
4. Build पूरा होने तक प्रतीक्षा करें। `flutter analyze` या `flutter test` में त्रुटि आने पर workflow लाल होगा; उस स्थिति में Logs साझा करें।
5. सफल run खोलें → नीचे Artifacts में `nexora-gaming-debug-apk` डाउनलोड करें। ZIP को extract करें; अंदर `app-debug.apk` होगी।

## 3. Termux वैकल्पिक Git तरीका
अगर ZIP extract और GitHub पर upload browser से नहीं करना चाहते, Termux में:

```bash
pkg update -y && pkg upgrade -y
pkg install git unzip -y
termux-setup-storage
mkdir -p ~/nexora && cd ~/nexora
unzip /sdcard/Download/nexora_gaming_fixed.zip
cd nexora_gaming
```

फिर GitHub पर खाली repository बनाकर उसके HTTPS URL से:

```bash
git init
git branch -M main
git add .
git commit -m "Prepare Nexora Gaming Android build"
git remote add origin https://github.com/YOUR_USERNAME/nexora-gaming.git
git push -u origin main
```
`YOUR_USERNAME` को अपने GitHub username से बदलें। GitHub password की जगह Personal Access Token मांगा जा सकता है; token किसी के साथ साझा न करें।

## जरूरी सीमाएं
- यह workflow APK बनाने की कोशिश करेगा; APK बनने की गारंटी नहीं। Analyze/test या build में error आए तो Actions के लाल log की आखिरी 50-100 lines भेजें।
- अभी Firebase सेटअप नहीं है। ऐप demo/local mode में ही रहेगा; असली ऑनलाइन Login, cloud sync, uploads और AI सुविधाएँ स्वतः चालू नहीं होंगी।
- यह debug APK है, सार्वजनिक रिलीज़/Play Store के लिए signed release APK नहीं।
- `flutter create` Android platform scaffolding/wrapper generate करता है। इसे cloud runner पर चलाया जाता है, फोन पर नहीं।
