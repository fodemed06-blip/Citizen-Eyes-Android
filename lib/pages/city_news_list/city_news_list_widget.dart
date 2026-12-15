import '/backend/backend.dart';
import '/pages/home_page/widgets/city_home_sections.dart';
import 'package:flutter/material.dart';

/// Toutes les actualités de la ville de l'utilisateur.
class CityNewsListWidget extends StatelessWidget {
  const CityNewsListWidget({super.key});

  static String routeName = 'CityNewsList';
  static String routePath = '/cityNews';

  @override
  Widget build(BuildContext context) {
    final city = currentCityName();
    return Scaffold(
      backgroundColor: kCityBg,
      appBar: cityAppBar(context, tr(context, 'home_city_news')),
      body: city.isEmpty
          ? ListView(children: [
              CityEmptyState(
                  icon: Icons.newspaper,
                  message: cityEmptyMessage(context, 'home_no_news')),
            ])
          : StreamBuilder<List<CityNewsRecord>>(
              stream: queryCityNewsRecord(city: currentCityKey()),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CityLoader();
                final news = snapshot.data!;
                if (news.isEmpty) {
                  return ListView(children: [
                    CityEmptyState(
                        icon: Icons.newspaper,
                        message: cityEmptyMessage(context, 'home_no_news')),
                  ]);
                }
                return ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  children: [
                    for (final n in news)
                      CityListTile(
                        title: n.title,
                        subtitle: [
                          fmtDate(context, n.publishedAt, 'd MMMM y'),
                          if (n.summary.isNotEmpty) n.summary,
                        ].join(' · '),
                        imageUrl: n.imageUrl,
                        onTap: () =>
                            openCityContent(context, 'news', n.reference.id),
                      ),
                  ],
                );
              },
            ),
    );
  }
}
