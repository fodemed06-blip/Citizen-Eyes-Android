import '/auth/firebase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/interest_tracking/interest_tracking.dart';
import '/components/creat_reportings/creat_reportings_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_web_view.dart';
import '/flutter_flow/form_field_controller.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webviewx_plus/webviewx_plus.dart';
import 'news_page_model.dart';
export 'news_page_model.dart';

class NewsPageWidget extends StatefulWidget {
  const NewsPageWidget({super.key});

  static String routeName = 'NewsPage';
  static String routePath = '/newsPage';

  @override
  State<NewsPageWidget> createState() => _NewsPageWidgetState();
}

class _NewsPageWidgetState extends State<NewsPageWidget> {
  late NewsPageModel _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);

  static const _categories = [
    'Toutes',
    'Politique',
    'Climat',
    'Crime',
    'Environnement',
    'Urbanisme',
    'Sport',
    'Social',
    'Innovation',
    'Événement',
    'Vidéos',
  ];

  static const _categoryKeywords = {
    'Toutes': 'france',
    'Politique': 'politics',
    'Climat': 'climate',
    'Crime': 'crime',
    'Environnement': 'ecology',
    'Urbanisme': 'urban',
    'Risque naturel': 'disaster',
    'Sport': 'sport',
    'Social': 'society',
    'Innovation': 'technology',
    'Événement': 'celebration',
  };

  String _selectedCategory = 'Toutes';
  String? _currentLang;
  bool _isSearching = false;
  Future<List<Map<String, dynamic>>>? _feedFuture;

  static Map<String, String> _localeToNewsParams(String lang) {
    switch (lang) {
      case 'en': return {'hl': 'en', 'gl': 'US', 'ceid': 'US:en'};
      case 'es': return {'hl': 'es', 'gl': 'ES', 'ceid': 'ES:es'};
      case 'pt': return {'hl': 'pt-BR', 'gl': 'BR', 'ceid': 'BR:pt-419'};
      case 'ar': return {'hl': 'ar', 'gl': 'EG', 'ceid': 'EG:ar'};
      default:   return {'hl': 'fr', 'gl': 'FR', 'ceid': 'FR:fr'};
    }
  }

  static Map<String, String> _localeToYoutubeParams(String lang) {
    switch (lang) {
      case 'en': return {'relevanceLanguage': 'en', 'regionCode': 'US'};
      case 'es': return {'relevanceLanguage': 'es', 'regionCode': 'ES'};
      case 'pt': return {'relevanceLanguage': 'pt', 'regionCode': 'BR'};
      case 'ar': return {'relevanceLanguage': 'ar', 'regionCode': 'EG'};
      default:   return {'relevanceLanguage': 'fr', 'regionCode': 'FR'};
    }
  }

  static const _urbanismKeywordByLang = {
    'fr': 'urbanisme',
    'en': 'urban planning',
    'es': 'urbanismo',
    'pt': 'urbanismo',
    'ar': 'التخطيط العمراني',
  };

  List<dynamic> _extractItems(ApiCallResponse resp) =>
      (getJsonField(resp.jsonBody, r'''$.items''') as List?) ?? [];

  // APIs occasionally return titles/descriptions with literal HTML entities
  // (e.g. "isn&#39;t") instead of the decoded character — clean those up.
  String _decodeHtmlEntities(String text) {
    if (!text.contains('&')) return text;
    return text
        .replaceAllMapped(RegExp(r'&#(\d+);'),
            (m) => String.fromCharCode(int.parse(m.group(1)!)))
        .replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'),
            (m) => String.fromCharCode(int.parse(m.group(1)!, radix: 16)))
        .replaceAll('&apos;', "'")
        .replaceAll('&quot;', '"')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&');
  }

  Map<String, dynamic> _normalizeArticle(dynamic item, String category, int index) {
    final author = getJsonField(item, r'''$.author''')?.toString() ?? '';
    return {
      'type': 'article',
      'title': _decodeHtmlEntities(getJsonField(item, r'''$.title''')?.toString() ?? ''),
      'description':
          _decodeHtmlEntities(getJsonField(item, r'''$.description''')?.toString() ?? ''),
      'author': author.isNotEmpty ? author : 'Google News',
      'pubDate': getJsonField(item, r'''$.pubDate''')?.toString() ?? '',
      'imageUrl': _getImageUrl(item, category, index),
      'videoId': '',
      'raw': item,
    };
  }

  Map<String, dynamic> _normalizeVideo(dynamic item) {
    final videoId = getJsonField(item, r'''$.id.videoId''')?.toString() ?? '';
    final author = getJsonField(item, r'''$.snippet.channelTitle''')?.toString() ?? '';
    final thumb =
        getJsonField(item, r'''$.snippet.thumbnails.medium.url''')?.toString() ?? '';
    return {
      'type': 'video',
      'title':
          _decodeHtmlEntities(getJsonField(item, r'''$.snippet.title''')?.toString() ?? ''),
      'description': _decodeHtmlEntities(
          getJsonField(item, r'''$.snippet.description''')?.toString() ?? ''),
      'author': author.isNotEmpty ? _decodeHtmlEntities(author) : 'YouTube',
      'pubDate': getJsonField(item, r'''$.snippet.publishedAt''')?.toString() ?? '',
      'imageUrl':
          thumb.isNotEmpty ? thumb : 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg',
      'videoId': videoId,
      'raw': item,
    };
  }

  // Attaches a small "you might also like" slice of sibling videos to each
  // video item, reusing the batch already fetched for this category (no
  // extra API calls / quota).
  List<Map<String, dynamic>> _attachRelatedVideos(List<Map<String, dynamic>> videos) {
    for (final v in videos) {
      v['relatedVideos'] = videos
          .where((o) => o['videoId'] != v['videoId'])
          .take(4)
          .map((o) => {
                'title': o['title'],
                'videoId': o['videoId'],
                'imageUrl': o['imageUrl'],
                'author': o['author'],
              })
          .toList();
    }
    return videos;
  }

  // Pins a video in position 0 (autoplay candidate) then shuffles the rest.
  // Falls back to an article-only, shuffled list when no video is available.
  List<Map<String, dynamic>> _withFeaturedVideo(
      List<Map<String, dynamic>> videos, List<Map<String, dynamic>> articles) {
    if (videos.isEmpty) {
      return (([...articles])..shuffle()).take(15).toList();
    }
    final featured = videos.first;
    final rest = [...videos.skip(1), ...articles]..shuffle();
    return [featured, ...rest].take(15).toList();
  }

  Future<List<Map<String, dynamic>>> _fetchFeedForCategory(String cat, String lang) async {
    final city = valueOrDefault<String>(currentUserDocument?.cityname, '');
    final yp = _localeToYoutubeParams(lang);

    if (cat == 'Vidéos') {
      final keyword = _urbanismKeywordByLang[lang] ?? 'urbanisme';
      final resp = await APIYoutubeVideosCall.call(
        query: city.isNotEmpty ? '$keyword $city' : keyword,
        relevanceLanguage: yp['relevanceLanguage'],
        regionCode: yp['regionCode'],
      );
      final videos = _attachRelatedVideos(_extractItems(resp).map(_normalizeVideo).toList());
      return _withFeaturedVideo(videos, []);
    }

    final newsKeyword = _categoryKeywords[cat] ?? 'france';
    final np = _localeToNewsParams(lang);

    final results = await Future.wait([
      APIArticlesCall.call(
        selectedQuery: newsKeyword,
        hl: np['hl'], gl: np['gl'], ceid: np['ceid'],
      ),
      APIYoutubeVideosCall.call(
        query: city.isNotEmpty ? '$newsKeyword $city' : newsKeyword,
        relevanceLanguage: yp['relevanceLanguage'],
        regionCode: yp['regionCode'],
      ),
      APIYoutubeVideosCall.call(
        query: newsKeyword,
        relevanceLanguage: yp['relevanceLanguage'],
        regionCode: yp['regionCode'],
      ),
    ]);

    final articleItems = _extractItems(results[0]);
    final articles = [
      for (var i = 0; i < articleItems.length; i++)
        _normalizeArticle(articleItems[i], cat, i),
    ];
    final localVideos = _extractItems(results[1]).map(_normalizeVideo).toList();
    final generalVideos = _extractItems(results[2]).map(_normalizeVideo).toList();

    final seen = <String>{};
    final videos = _attachRelatedVideos([...localVideos, ...generalVideos]
        .where((v) => seen.add(v['videoId'] as String))
        .toList());

    return _withFeaturedVideo(videos, articles);
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => NewsPageModel());

    _model.textController ??= TextEditingController(
        text: valueOrDefault<String>(
      valueOrDefault(currentUserDocument?.cityname, ''),
      'Paris',
    ));
    _model.textFieldFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = FFLocalizations.of(context).languageCode;
    if (_currentLang != lang) {
      _currentLang = lang;
      _feedFuture = _fetchFeedForCategory(_selectedCategory, lang);
      final p = _localeToNewsParams(lang);
      _model.articlesSearchFuture = APIArticlesCall.call(
        selectedQuery: valueOrDefault<String>(
          _model.textController?.text,
          'news',
        ),
        hl: p['hl'], gl: p['gl'], ceid: p['ceid'],
      );
    }
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  // Maps common French news words to English Flickr tags for better image match
  static const _frToEn = {
    'canicule': 'heatwave', 'incendie': 'fire', 'inondation': 'flood',
    'greve': 'strike', 'election': 'election', 'police': 'police',
    'accident': 'accident', 'sante': 'health', 'medical': 'medical',
    'meteo': 'weather', 'tempete': 'storm', 'seisme': 'earthquake',
    'guerre': 'war', 'migrant': 'migration', 'logement': 'housing',
    'transport': 'transport', 'ecole': 'school', 'justice': 'justice',
    'paris': 'paris', 'france': 'france', 'europe': 'europe',
  };

  String _getImageUrl(dynamic article, String category, int index) {
    final thumb = getJsonField(article, r'''$.thumbnail''')?.toString() ?? '';
    if (thumb.isNotEmpty && !thumb.contains('null')) return thumb;

    // Extract a keyword from the title for more relevant images
    final title = getJsonField(article, r'''$.title''')?.toString() ?? '';
    final normalized = title.toLowerCase()
        .replaceAll(RegExp(r'[àâä]'), 'a')
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[îï]'), 'i')
        .replaceAll(RegExp(r'[ôö]'), 'o')
        .replaceAll(RegExp(r'[ùûü]'), 'u')
        .replaceAll(RegExp(r'[^a-z\s]'), ' ');
    final titleKw = normalized.split(' ')
        .where((w) => _frToEn.containsKey(w))
        .map((w) => _frToEn[w]!)
        .firstOrNull;

    final categoryKw = _categoryKeywords[category] ?? 'france';
    final kw = titleKw != null ? '$titleKw,$categoryKw' : categoryKw;
    return 'https://loremflickr.com/600/300/$kw?lock=$index';
  }

  String _stripHtml(String html) =>
      html.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&nbsp;', ' ').trim();

  String _formatDate(String pubDate, BuildContext context) {
    if (pubDate.isEmpty) return '';
    try {
      final l = FFLocalizations.of(context);
      final dt = DateTime.parse(pubDate.replaceAll(' ', 'T'));
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 5)  return l.getText('news_just_now');
      if (diff.inMinutes < 60) return l.getText('news_min_ago').replaceAll('{n}', '${diff.inMinutes}');
      if (diff.inHours < 24)   return l.getText('news_hour_ago').replaceAll('{n}', '${diff.inHours}');
      if (diff.inDays == 1)    return l.getText('news_yesterday');
      if (diff.inDays < 7)     return l.getText('news_days_ago').replaceAll('{n}', '${diff.inDays}');
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return pubDate.length > 10 ? pubDate.substring(0, 10) : pubDate;
    }
  }

  String _estimateReadTime(String text, BuildContext context) {
    final words = text.trim().split(RegExp(r'\s+')).length;
    final minutes = (words / 200).ceil().clamp(1, 99);
    return '$minutes ${FFLocalizations.of(context).getText('news_min_read')}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: _lightBg,
        // Remonté au-dessus de la barre de navigation flottante.
        floatingActionButton: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
          child: FloatingActionButton(
          onPressed: () async {
            await showModalBottomSheet(
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              enableDrag: false,
              context: context,
              builder: (context) {
                return WebViewAware(
                  child: GestureDetector(
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                    child: Padding(
                      padding: MediaQuery.viewInsetsOf(context),
                      child: Container(
                        height: MediaQuery.sizeOf(context).height * 0.92,
                        child: CreatReportingsWidget(),
                      ),
                    ),
                  ),
                );
              },
            ).then((value) => safeSetState(() {}));
          },
          backgroundColor: _primaryGreen,
          elevation: 8.0,
          child: Icon(Icons.add, color: Colors.white, size: 28.0),
          ),
        ),
        body: SafeArea(
          top: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search bar
              Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: AuthUserStreamWidget(
                  builder: (context) => TextFormField(
                    controller: _model.textController,
                    focusNode: _model.textFieldFocusNode,
                    onFieldSubmitted: (_) {
                      final query = _model.textController.text.trim();
                      if (query.isEmpty) return;
                      final p = _localeToNewsParams(FFLocalizations.of(context).languageCode);
                      _model.articlesSearchFuture = APIArticlesCall.call(
                        selectedQuery: query,
                        hl: p['hl'], gl: p['gl'], ceid: p['ceid'],
                      );
                      logInterest(
                        theme: query.toLowerCase(),
                        source: 'search',
                        label: query,
                      );
                      safeSetState(() {
                        _isSearching = true;
                        _selectedCategory = '';
                      });
                    },
                    decoration: InputDecoration(
                      hintText: FFLocalizations.of(context).getText('news_search_hint'),
                      hintStyle: GoogleFonts.readexPro(
                        fontSize: 14,
                        color: Color(0xFF9CA3AF),
                      ),
                      prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
                      suffixIcon: _isSearching
                          ? IconButton(
                              icon: Icon(Icons.close, color: Color(0xFF9CA3AF), size: 18),
                              onPressed: () {
                                _model.textController?.clear();
                                safeSetState(() {
                                  _isSearching = false;
                                  _selectedCategory = 'Toutes';
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.transparent),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: _primaryGreen, width: 1.5),
                      ),
                    ),
                    style: GoogleFonts.readexPro(fontSize: 14, color: Color(0xFF1A1A1A)),
                    cursorColor: _primaryGreen,
                  ),
                ),
              ),

              // Category chips
              SizedBox(
                height: 44,
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 4),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, i) {
                    final cat = _categories[i];
                    final selected = cat == _selectedCategory;
                    return Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          safeSetState(() {
                            _selectedCategory = cat;
                            _isSearching = false;
                          });
                          final lang = FFLocalizations.of(context).languageCode;
                          _model.selectedquery = cat;
                          _feedFuture = _fetchFeedForCategory(cat, lang);
                          if (cat != 'Toutes' && cat != 'Vidéos') {
                            logInterest(
                              theme: _categoryKeywords[cat] ?? 'france',
                              source: 'chip',
                              label: cat,
                            );
                          }
                          safeSetState(() {});
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: selected ? _primaryGreen : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected ? _primaryGreen : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            FFLocalizations.of(context).getText('cat_$cat').isNotEmpty
                                ? FFLocalizations.of(context).getText('cat_$cat')
                                : cat,
                            style: GoogleFonts.readexPro(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: selected ? Colors.white : Color(0xFF4B5563),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 8),

              // Article list
              Expanded(
                child: _isSearching
                    ? FutureBuilder<ApiCallResponse>(
                        future: _model.articlesSearchFuture,
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                              ),
                            );
                          }
                          final items = ((getJsonField(
                                    snapshot.data!.jsonBody,
                                    r'''$.items''',
                                  ) as List?) ??
                                  [])
                              .take(15)
                              .toList();
                          final articles = [
                            for (var i = 0; i < items.length; i++)
                              _normalizeArticle(items[i], _selectedCategory, i),
                          ];
                          return _buildFeedList(articles);
                        },
                      )
                    : FutureBuilder<List<Map<String, dynamic>>>(
                        future: _feedFuture,
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                              ),
                            );
                          }
                          return _buildFeedList(snapshot.data!);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedList(List<Map<String, dynamic>> articles) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: articles.length + 1,
      itemBuilder: (context, index) {
        if (index == articles.length) {
          return _buildSubscribeSection(context);
        }
        return _buildArticleCard(context, articles[index], index);
      },
    );
  }

  Widget _buildArticleCard(BuildContext context, Map<String, dynamic> article, int index) {
    final isVideo = article['type'] == 'video';
    final videoId = article['videoId'] as String? ?? '';
    final title = article['title'] as String? ?? '';
    final rawDescription = article['description'] as String? ?? '';
    final pubDate = article['pubDate'] as String? ?? '';
    final imageUrl = article['imageUrl'] as String? ?? '';

    final description = _stripHtml(rawDescription);
    final source = article['author'] as String? ?? (isVideo ? 'YouTube' : 'Google News');
    final formattedDate = _formatDate(pubDate, context);
    final readTime = _estimateReadTime(title + ' ' + description, context);
    final isFeatured = index == 0;
    final autoplay = isFeatured && isVideo && videoId.isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: autoplay
            ? null
            : () {
          final enriched = isVideo
              ? <String, dynamic>{
                  'title': title,
                  'author': source,
                  'pubDate': pubDate,
                  'description': rawDescription,
                  'link': 'https://www.youtube.com/watch?v=$videoId',
                  '_videoId': videoId,
                  '_relatedVideos': article['relatedVideos'] ?? [],
                }
              : Map<String, dynamic>.from(article['raw'] as Map? ?? {});
          enriched['_previewImage'] = imageUrl;
          context.pushNamed(
            ArticlePageWidget.routeName,
            queryParameters: {
              'articleData': serializeParam(enriched, ParamType.JSON),
            }.withoutNulls,
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                blurRadius: isFeatured ? 14 : 8,
                color: Colors.black.withOpacity(isFeatured ? 0.08 : 0.05),
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Image + badges ───────────────────────────────
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    child: autoplay
                        ? SizedBox(
                            width: MediaQuery.sizeOf(context).width - 32,
                            height: 220,
                            child: FlutterFlowWebView(
                              key: ValueKey('autoplay_$videoId'),
                              content:
                                  '<html><body style="margin:0;padding:0;background:#000;">'
                                  '<iframe src="https://www.youtube.com/embed/$videoId?autoplay=1&mute=1&playsinline=1&modestbranding=1&rel=0&iv_load_policy=3" '
                                  'width="100%" height="100%" style="border:0;" '
                                  'allow="autoplay; encrypted-media; fullscreen" allowfullscreen></iframe>'
                                  '</body></html>',
                              html: true,
                              width: MediaQuery.sizeOf(context).width - 32,
                              height: 220,
                              verticalScroll: false,
                              horizontalScroll: false,
                            ),
                          )
                        : Stack(
                      children: [
                        Image.network(
                          imageUrl,
                          width: double.infinity,
                          height: isFeatured ? 220 : 175,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: isFeatured ? 220 : 175,
                            color: Color(0xFFE8F4EE),
                            child: Center(
                              child: Icon(Icons.article_outlined,
                                  color: _primaryGreen.withOpacity(0.3), size: 48),
                            ),
                          ),
                        ),
                        // Gradient at bottom of image
                        Positioned(
                          bottom: 0, left: 0, right: 0,
                          child: Container(
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withOpacity(0.40),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (isVideo)
                          Positioned.fill(
                            child: Center(
                              child: Container(
                                width: 52, height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.45),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.play_arrow_rounded,
                                    color: Colors.white, size: 30),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Category badge – top left (hidden while the video is autoplaying,
                  // it would sit on top of YouTube's own player chrome)
                  if (!autoplay)
                  Positioned(
                    top: 12, left: 12,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _primaryGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isVideo
                            ? 'Vidéo'
                            : _selectedCategory == 'Toutes'
                                ? FFLocalizations.of(context).getText('article_news_badge')
                                : FFLocalizations.of(context).getText('cat_$_selectedCategory').isNotEmpty
                                    ? FFLocalizations.of(context).getText('cat_$_selectedCategory')
                                    : _selectedCategory,
                        style: GoogleFonts.readexPro(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                  // Read-time badge – top right (hidden while the video is autoplaying)
                  if (!autoplay)
                  Positioned(
                    top: 12, right: 12,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.48),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.schedule, size: 10, color: Colors.white),
                          SizedBox(width: 3),
                          Text(
                            readTime,
                            style: GoogleFonts.readexPro(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // ─── Content ──────────────────────────────────────
              Padding(
                padding: EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Source + date row
                    Row(
                      children: [
                        Container(
                          width: 7, height: 7,
                          decoration: BoxDecoration(
                            color: _primaryGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            source,
                            style: GoogleFonts.readexPro(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _primaryGreen,
                              letterSpacing: 0.2,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (formattedDate.isNotEmpty) ...[
                          SizedBox(width: 8),
                          Text(
                            formattedDate,
                            style: GoogleFonts.readexPro(
                              fontSize: 11,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ],
                    ),

                    SizedBox(height: 8),

                    // Title
                    Text(
                      title,
                      style: GoogleFonts.outfit(
                        fontSize: isFeatured ? 17 : 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                        height: 1.35,
                      ),
                      maxLines: isFeatured ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Description
                    if (description.isNotEmpty) ...[
                      SizedBox(height: 6),
                      Text(
                        description,
                        style: GoogleFonts.readexPro(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                          height: 1.45,
                        ),
                        maxLines: isFeatured ? 3 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    SizedBox(height: 12),
                    Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)),
                    SizedBox(height: 10),

                    // Footer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(isVideo ? Icons.play_circle_outline : Icons.open_in_new_rounded,
                                size: 13, color: Color(0xFF9CA3AF)),
                            SizedBox(width: 5),
                            Text(
                              isVideo ? 'Regarder la vidéo' : 'Lire l\'article',
                              style: GoogleFonts.readexPro(
                                fontSize: 12,
                                color: Color(0xFF9CA3AF),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Icon(Icons.bookmark_border,
                            size: 20, color: Color(0xFF9CA3AF)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubscribeSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 8, bottom: 16),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Color(0xFFE8F4EE),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              FFLocalizations.of(context).getText('news_subscribe_title'),
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            SizedBox(height: 6),
            Text(
              FFLocalizations.of(context).getText('news_subscribe_desc'),
              style: GoogleFonts.readexPro(
                fontSize: 13,
                color: Color(0xFF6B7280),
                height: 1.4,
              ),
            ),
            SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                hintText: FFLocalizations.of(context).getText('news_subscribe_hint'),
                hintStyle: GoogleFonts.readexPro(
                  fontSize: 13,
                  color: Color(0xFF9CA3AF),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              style: GoogleFonts.readexPro(fontSize: 14),
            ),
            SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  FFLocalizations.of(context).getText('news_subscribe_btn'),
                  style: GoogleFonts.readexPro(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
