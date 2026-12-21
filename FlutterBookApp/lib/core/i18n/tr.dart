import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _languagePrefKey = 'app_language';

/// The language picked in the app ('tr' / 'en'), or null to follow the phone.
final ValueNotifier<String?> appLanguage = ValueNotifier<String?>(null);

bool isTurkish() =>
    (appLanguage.value ?? PlatformDispatcher.instance.locale.languageCode) ==
    'tr';

/// Loads the saved choice. Called once, before the app is drawn.
Future<void> loadAppLanguage() async {
  final sp = await SharedPreferences.getInstance();
  appLanguage.value = sp.getString(_languagePrefKey);
}

Future<void> setAppLanguage(String languageCode) async {
  appLanguage.value = languageCode;
  final sp = await SharedPreferences.getInstance();
  await sp.setString(_languagePrefKey, languageCode);
}

/// Returns [text] in the selected language. The key is the English text itself,
/// so a text without a translation stays English.
/// Values go into {0}, {1}...: tr("Author: {0}", [name]).
String tr(String text, [List<Object?> args = const []]) {
  String result = isTurkish() ? (_turkish[text] ?? text) : text;
  for (int i = 0; i < args.length; i++) {
    result = result.replaceAll('{$i}', '${args[i]}');
  }
  return result;
}

const Map<String, String> _turkish = {
  // Login
  "Username": "Kullanıcı adı",
  "Password": "Şifre",
  "Login": "Giriş",
  "How to Login?": "Nasıl Girilir?",
  "username: user1\npassword: pass\n\n10 users\nare saved for demo.\nYou can switch number\nfor user 1-10.\n\nHopes you having fun.":
      "kullanıcı adı: user1\nşifre: pass\n\nDemo için 10 kullanıcı\nkayıtlı. Sondaki sayıyı\n1 ile 10 arasında\ndeğiştirebilirsin.\n\nİyi eğlenceler.",
  "Wrong username or password.": "Kullanıcı adı veya şifre yanlış.",

  // Request errors
  "Could not reach the server. Check your connection and try again.":
      "Sunucuya ulaşılamadı. Bağlantını kontrol edip tekrar dene.",
  "Your session has expired. Please log in again.":
      "Oturumun sona erdi. Lütfen tekrar giriş yap.",
  "You are not allowed to do this.": "Bu işlem için yetkin yok.",
  "Server error. Please try again later.":
      "Sunucu hatası. Lütfen daha sonra tekrar dene.",
  "The request failed. Please try again.":
      "İstek başarısız oldu. Lütfen tekrar dene.",
  "Try again": "Tekrar dene",

  // Contact
  "Contact the developer": "Geliştiriciye yaz",
  "Subject": "Konu",
  "Message": "Mesaj",
  "Cancel": "Vazgeç",
  "Open mail app": "E-posta uygulamasını aç",
  "Write a message first.": "Önce bir mesaj yaz.",
  "No mail app was found. You can write to {0}.":
      "E-posta uygulaması bulunamadı. {0} adresine yazabilirsin.",

  // Home
  "My Books": "Kitaplarım",
  "Recommends": "Öneriler",
  "Profile": "Profil",
  "Exit": "Çıkış",

  // Books
  "Author: {0}": "Yazar: {0}",
  "{0} Reviews": "{0} değerlendirme",
  "Rate this book": "Bu kitabı puanla",
  "Add Book": "Kitabı Ekle",
  "Remove Book": "Kitabı Kaldır",

  // Recommendations
  "User": "Kullanıcı",
  "Book": "Kitap",
  "BY FRIEND": "ARKADAŞINDAN",
  "BESTSELLERS": "ÇOK OKUNANLAR",
  "BESTSELLER": "ÇOK OKUNAN",
  "HIGHEST RATING": "EN YÜKSEK PUAN",
  "BY RANDOM": "RASTGELE",
  "Total Read Book : {0}": "Okuduğu kitap : {0}",
  "Following : {0}": "Takip ettiği : {0}",
  "Followers : {0}": "Takipçi : {0}",
  "Follow": "Takip et",
  "{0} is not following anymore.": "{0} artık takip edilmiyor.",

  // Profile
  "Followers": "Takipçi",
  "Following": "Takip",
  "Read Books": "Okunan",
  "User Profile": "Kullanıcı",
  "Total Book Read": "Okuduğu kitap",
  "{0} is succesfully removed": "{0} listeden çıkarıldı",
  "Failed. Follower is not removed.": "Olmadı. Takipçi çıkarılamadı.",
  "Failed. Following is not removed.": "Olmadı. Takip bırakılamadı.",

  // Dialogs
  "Ok": "Tamam",
  "Yes": "Evet",
  "No": "Hayır",
};
