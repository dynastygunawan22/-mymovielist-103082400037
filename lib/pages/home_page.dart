// Halaman wadah utama dengan BottomNavigationBar 3 tab dan IndexedStack agar state tab terjaga.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import 'beranda_page.dart';
import 'film_list_page.dart';
import 'profil_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const List<Widget> _halaman = [
    BerandaPage(),
    FilmListPage(),
    ProfilPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();

    return Obx(
      () => Scaffold(
        body: IndexedStack(index: c.tabIndex.value, children: _halaman),
        bottomNavigationBar: NavigationBar(
          selectedIndex: c.tabIndex.value,
          onDestinationSelected: (index) => c.tabIndex.value = index,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.movie_outlined),
              selectedIcon: Icon(Icons.movie_rounded),
              label: 'Daftar Film',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
