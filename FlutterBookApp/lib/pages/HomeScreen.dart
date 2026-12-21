import 'package:flutter/material.dart';
import 'package:flutter_book_app/core/i18n/language_switch.dart';
import 'package:flutter_book_app/core/i18n/tr.dart';
import 'package:flutter_book_app/httprequest/ApiClient.dart';
import 'package:flutter_book_app/pages/MyReadBookScreen.dart';
import 'package:flutter_book_app/pages/profile/ProfilScreen.dart';
import 'package:flutter_book_app/pages/RecommendScreen.dart';
import 'package:flutter_book_app/util/ProductColor.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;
  List<String> get titles =>
      [tr("My Books"), tr("Recommends"), tr("Profile")];
  final colors = [ProductColor.green, ProductColor.blue, ProductColor.pink];

  final screens = [MyReadBookScreen(), RecommendScreen(), ProfilScreen()];
  final backgroundColor = Colors.blue;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: appLanguage,
        builder: (context, language, _) => _buildScreen(language));
  }

  Widget _buildScreen(String? language) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors[currentIndex],
        foregroundColor: Colors.white,
        title: Text(titles[currentIndex]),
        actions: [
          LanguageSwitchButton(
              style: TextButton.styleFrom(foregroundColor: Colors.white)),
        ],
      ),
      // The key draws the open tab again in the new language.
      body: KeyedSubtree(
          key: ValueKey(language), child: screens[currentIndex]),
      backgroundColor: Colors.red,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() {
          if (index == screens.length) {
            ApiClient.logout();
          } else {
            currentIndex = index;
          }
        }),
        backgroundColor: Colors.blue,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(
                Icons.my_library_books,
              ),
              label: titles[0],
              backgroundColor: colors[0]),
          BottomNavigationBarItem(
              icon: const Icon(Icons.recommend),
              label: titles[1],
              backgroundColor: colors[1]),
          BottomNavigationBarItem(
              icon: const Icon(Icons.person),
              label: titles[2],
              backgroundColor: colors[2]),
          BottomNavigationBarItem(
              icon: const Icon(Icons.exit_to_app), label: tr("Exit")),
        ],
      ),
    );
  }
}
