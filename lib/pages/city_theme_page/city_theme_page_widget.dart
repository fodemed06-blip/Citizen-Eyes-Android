import '/backend/backend.dart';
import '/pages/home_page/widgets/city_home_sections.dart';
import 'package:flutter/material.dart';

/// Liste des fiches d'une thématique (Démarches, Culture, Sport…).
class CityThemePageWidget extends StatelessWidget {
  const CityThemePageWidget({super.key, required this.theme});

  final String? theme;

  static String routeName = 'CityThemePage';
  static String routePath = '/cityTheme';

  @override
  Widget build(BuildContext context) {
    final t = cityThemeById(theme ?? '');
    final city = currentCityName();
    Widget empty() => ListView(children: [
          CityEmptyState(
              icon: t.icon,
              message: cityEmptyMessage(context, 'home_no_theme_content')),
        ]);
    return Scaffold(
      backgroundColor: kCityBg,
      appBar: cityAppBar(context, tr(context, t.labelKey)),
      body: city.isEmpty
          ? empty()
          : StreamBuilder<List<CityPagesRecord>>(
              stream: queryCityPagesRecord(city: currentCityKey(), theme: t.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CityLoader();
                final pages = snapshot.data!;
                if (pages.isEmpty) return empty();
                return ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  children: [
                    for (final p in pages)
                      CityListTile(
                        title: p.title,
                        subtitle: p.summary,
                        imageUrl: p.imageUrl,
                        onTap: () =>
                            openCityContent(context, 'page', p.reference.id),
                      ),
                  ],
                );
              },
            ),
    );
  }
}
