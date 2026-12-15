import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_web_view.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'article_page_model.dart';
export 'article_page_model.dart';

class ArticlePageWidget extends StatefulWidget {
  const ArticlePageWidget({
    super.key,
    required this.articleData,
  });

  final dynamic articleData;

  static String routeName = 'ArticlePage';
  static String routePath = '/articlePage';

  @override
  State<ArticlePageWidget> createState() => _ArticlePageWidgetState();
}

class _ArticlePageWidgetState extends State<ArticlePageWidget> {
  late ArticlePageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ArticlePageModel());
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  String _getImageUrl() {
    // 1. Image passée depuis la carte (même visuel garanti)
    final preview =
        getJsonField(widget.articleData, r'''$._previewImage''')?.toString() ?? '';
    if (preview.isNotEmpty && !preview.contains('null')) return preview;
    // 2. Thumbnail fourni par l'API
    final thumb =
        getJsonField(widget.articleData, r'''$.thumbnail''')?.toString() ?? '';
    if (thumb.isNotEmpty && !thumb.contains('null')) return thumb;
    // 3. Fallback loremflickr basé sur le titre
    final title =
        getJsonField(widget.articleData, r'''$.title''')?.toString() ?? '';
    final words = title.split(' ').where((w) => w.length > 4).toList();
    final kw = words.isEmpty
        ? 'news'
        : words.first.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    return 'https://loremflickr.com/800/400/$kw?lock=${title.hashCode.abs() % 200}';
  }

  // Extracts each <a> tag's visible text from HTML (one entry per link)
  List<String> _extractCoverage(String html) {
    final regex = RegExp(r'<a[^>]*>([^<]+)</a>', caseSensitive: false);
    return regex
        .allMatches(html)
        .map((m) => m.group(1)?.trim() ?? '')
        .where((t) => t.length > 10)
        .toList();
  }

  String _formatDate(String pubDate) {
    if (pubDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(pubDate.replaceAll(' ', 'T'));
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
      if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
      if (diff.inDays == 1) return 'Hier';
      if (diff.inDays < 7) return 'Il y a ${diff.inDays}j';
      const months = [
        'jan', 'fév', 'mar', 'avr', 'mai', 'juin',
        'juil', 'août', 'sep', 'oct', 'nov', 'déc'
      ];
      return '${dt.day} ${months[dt.month - 1]}. ${dt.year}';
    } catch (_) {
      return pubDate.length > 10 ? pubDate.substring(0, 10) : pubDate;
    }
  }

  // Splits "Titre de l'article - Nom du média" into [titre, source]
  (String, String) _splitTitleSource(String item) {
    final lastDash = item.lastIndexOf(' - ');
    if (lastDash > 0) {
      return (item.substring(0, lastDash).trim(), item.substring(lastDash + 3).trim());
    }
    return (item, '');
  }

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

  String get _videoId =>
      getJsonField(widget.articleData, r'''$._videoId''')?.toString() ?? '';

  List<dynamic> get _relatedVideos =>
      (getJsonField(widget.articleData, r'''$._relatedVideos''') as List?) ?? [];

  void _openVideo(dynamic video) {
    final videoId = getJsonField(video, r'''$.videoId''')?.toString() ?? '';
    final title = getJsonField(video, r'''$.title''')?.toString() ?? '';
    final author = getJsonField(video, r'''$.author''')?.toString() ?? '';
    final imageUrl = getJsonField(video, r'''$.imageUrl''')?.toString() ?? '';
    if (videoId.isEmpty) return;
    context.pushNamed(
      ArticlePageWidget.routeName,
      queryParameters: {
        'articleData': serializeParam(
          {
            'title': title,
            'author': author,
            'pubDate': '',
            'description': '',
            'link': 'https://www.youtube.com/watch?v=$videoId',
            '_videoId': videoId,
            '_previewImage': imageUrl,
          },
          ParamType.JSON,
        ),
      }.withoutNulls,
    );
  }

  Widget _buildVideoPlayer() {
    final html = '<html><body style="margin:0;padding:0;background:#000;">'
        '<iframe src="https://www.youtube.com/embed/$_videoId" width="100%" height="100%" '
        'style="border:0;" allow="autoplay; encrypted-media; fullscreen" allowfullscreen></iframe>'
        '</body></html>';
    return Column(
      children: [
        Container(
          height: 44,
          color: Colors.black,
          child: Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
              ),
            ),
          ),
        ),
        FlutterFlowWebView(
          key: ValueKey(_videoId),
          content: html,
          html: true,
          width: MediaQuery.sizeOf(context).width,
          height: 216,
          verticalScroll: false,
          horizontalScroll: false,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _decodeHtmlEntities(
        getJsonField(widget.articleData, r'''$.title''')?.toString() ?? '');
    final author = _decodeHtmlEntities(
        getJsonField(widget.articleData, r'''$.author''')?.toString() ?? '');
    final pubDate =
        getJsonField(widget.articleData, r'''$.pubDate''')?.toString() ?? '';
    final description = _decodeHtmlEntities(
        getJsonField(widget.articleData, r'''$.description''')?.toString() ?? '');
    final content = _decodeHtmlEntities(
        getJsonField(widget.articleData, r'''$.content''')?.toString() ?? '');
    final link =
        getJsonField(widget.articleData, r'''$.link''')?.toString() ?? '';

    final rawHtml = description.isNotEmpty ? description : content;
    final coverage = _extractCoverage(rawHtml);
    final formattedDate = _formatDate(pubDate);
    final source = author.isNotEmpty ? author : 'Google Actualités';

    // First item = main article, rest = related coverage
    final mainItem = coverage.isNotEmpty ? coverage.first : '';
    final relatedItems = coverage.length > 1 ? coverage.sublist(1) : <String>[];

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: _lightBg,
        body: SafeArea(
          top: true,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Hero image / video ──
                      _videoId.isNotEmpty
                          ? _buildVideoPlayer()
                          : Stack(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 260,
                            child: Image.network(
                              _getImageUrl(),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 260,
                                color: const Color(0xFFE8F4EE),
                                child: const Center(
                                  child: Icon(Icons.article_outlined,
                                      color: Color(0xFF9CA3AF), size: 48),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            height: 260,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x66000000), Colors.transparent],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child: GestureDetector(
                              onTap: () => context.pop(),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      blurRadius: 6,
                                      color: Colors.black.withOpacity(0.15),
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.arrow_back_ios_new,
                                    size: 18, color: Color(0xFF374151)),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // ── Content card ──
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 8,
                              color: Colors.black.withOpacity(0.05),
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Category badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD1FAE5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _videoId.isNotEmpty
                                    ? 'Vidéo'
                                    : FFLocalizations.of(context).getText('article_news_badge'),
                                style: GoogleFonts.readexPro(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _primaryGreen,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Title
                            Text(
                              title,
                              style: GoogleFonts.outfit(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1A1A1A),
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Source + date row
                            Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD1FAE5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.newspaper_outlined,
                                      size: 16, color: _primaryGreen),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        source,
                                        style: GoogleFonts.readexPro(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF374151),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (formattedDate.isNotEmpty)
                                        Text(
                                          formattedDate,
                                          style: GoogleFonts.readexPro(
                                            fontSize: 12,
                                            color: const Color(0xFF9CA3AF),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),
                            const Divider(color: Color(0xFFF3F4F6)),
                            const SizedBox(height: 16),

                            // ── Résumé de l'article / description de la vidéo ──
                            if (mainItem.isNotEmpty || (_videoId.isNotEmpty && description.isNotEmpty)) ...[
                              _buildSectionLabel(Icons.format_quote_rounded, FFLocalizations.of(context).getText('article_summary')),
                              const SizedBox(height: 10),
                              _buildMainArticleBlock(mainItem.isNotEmpty ? mainItem : description),
                              const SizedBox(height: 20),
                            ],

                            // ── Autres sources ──
                            if (relatedItems.isNotEmpty) ...[
                              _buildSectionLabel(Icons.newspaper_outlined, FFLocalizations.of(context).getText('article_coverage')),
                              const SizedBox(height: 12),
                              ...relatedItems.map((item) => _buildCoverageItem(item)),
                            ],

                            // ── Ces vidéos pourraient vous plaire ──
                            if (_videoId.isNotEmpty && _relatedVideos.isNotEmpty) ...[
                              _buildSectionLabel(Icons.video_library_outlined,
                                  'Ces vidéos pourraient vous plaire'),
                              const SizedBox(height: 12),
                              _buildRelatedVideos(_relatedVideos),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // ── CTA ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (link.isNotEmpty) await launchURL(link);
                    },
                    icon: const Icon(Icons.open_in_new,
                        size: 18, color: Colors.white),
                    label: Text(
                      FFLocalizations.of(context).getText('article_read_full'),
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 15, color: _primaryGreen),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _primaryGreen,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }

  Widget _buildMainArticleBlock(String item) {
    final (articleTitle, source) = _splitTitleSource(item);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9F4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBBE0CC), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            articleTitle,
            style: GoogleFonts.readexPro(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
              height: 1.5,
            ),
          ),
          if (source.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 6, height: 6,
                  decoration: const BoxDecoration(
                    color: _primaryGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  source,
                  style: GoogleFonts.readexPro(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _primaryGreen,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRelatedVideos(List<dynamic> videos) {
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: videos.length,
        itemBuilder: (context, i) {
          final video = videos[i];
          final title = _decodeHtmlEntities(
              getJsonField(video, r'''$.title''')?.toString() ?? '');
          final imageUrl = getJsonField(video, r'''$.imageUrl''')?.toString() ?? '';
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () => _openVideo(video),
              child: SizedBox(
                width: 130,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            imageUrl,
                            width: 130,
                            height: 82,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 130,
                              height: 82,
                              color: const Color(0xFFE8F4EE),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: Center(
                            child: Container(
                              width: 32, height: 32,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.45),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.play_arrow_rounded,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.readexPro(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF374151),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCoverageItem(String item) {
    final (articleTitle, source) = _splitTitleSource(item);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 5, height: 5,
            margin: const EdgeInsets.only(top: 7),
            decoration: const BoxDecoration(
              color: Color(0xFFBBE0CC),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  articleTitle,
                  style: GoogleFonts.readexPro(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF374151),
                    height: 1.4,
                  ),
                ),
                if (source.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    source,
                    style: GoogleFonts.readexPro(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _primaryGreen,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
