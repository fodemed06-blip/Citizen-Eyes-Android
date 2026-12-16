import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/translatable_text.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:async';
import '/index.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart'
    as smooth_page_indicator;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import 'reportings_details_model.dart';
export 'reportings_details_model.dart';

class ReportingsDetailsWidget extends StatefulWidget {
  const ReportingsDetailsWidget({
    super.key,
    required this.refReportings,
  });

  final DocumentReference? refReportings;

  static String routeName = 'ReportingsDetails';
  static String routePath = '/reportingsDetails';

  @override
  State<ReportingsDetailsWidget> createState() =>
      _ReportingsDetailsWidgetState();
}

class _ReportingsDetailsWidgetState extends State<ReportingsDetailsWidget> {
  late ReportingsDetailsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);
  static const _cardBg = Colors.white;
  static const _tagBg = Color(0xFFE8F5EF);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ReportingsDetailsModel());
    _model.textFieldCommentTextController ??= TextEditingController();
    _model.textFieldCommentFocusNode ??= FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ReportingsRecord>(
      stream: ReportingsRecord.getDocument(widget.refReportings!),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: _lightBg,
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
              ),
            ),
          );
        }

        final record = snapshot.data!;

        return Scaffold(
          key: scaffoldKey,
          backgroundColor: _lightBg,
          appBar: AppBar(
            backgroundColor: _primaryGreen,
            elevation: 0,
            automaticallyImplyLeading: false,
            leading: GestureDetector(
              onTap: () => context.pop(),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              FFLocalizations.of(context).getText('detail_title'),
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
            actions: [
              GestureDetector(
                onTap: () => context.pushNamed(
                  ReportpageWidget.routeName,
                  queryParameters: {
                    'refreport': serializeParam(record, ParamType.Document),
                  }.withoutNulls,
                  extra: <String, dynamic>{'refreport': record},
                ),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.report_problem_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageCarousel(record),
                  const SizedBox(height: 12),
                  _buildInfoCard(context, record),
                  const SizedBox(height: 12),
                  _buildCommentsSection(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageCarousel(ReportingsRecord record) {
    final images = record.photosPath.toList();
    final videos = record.videosPath.toList();
    final totalCount = images.length + videos.length;
    return Container(
      margin: EdgeInsets.fromLTRB(16, 12, 16, 0),
      height: 240,
      decoration: BoxDecoration(
        color: _lightBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            color: Colors.black.withOpacity(0.08),
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            PageView.builder(
              controller: _model.pageViewController ??=
                  PageController(initialPage: max(0, min(0, totalCount - 1))),
              scrollDirection: Axis.horizontal,
              itemCount: totalCount,
              itemBuilder: (context, index) {
                if (index >= images.length) {
                  return _VideoPlayerTile(
                    key: ValueKey(videos[index - images.length]),
                    videoUrl: videos[index - images.length],
                  );
                }
                final imageUrl = images[index];
                return InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      PageTransition(
                        type: PageTransitionType.fade,
                        child: FlutterFlowExpandedImageView(
                          image: Image.network(
                            valueOrDefault<String>(
                              imageUrl,
                              'https://www.pngplay.com/wp-content/uploads/8/Upload-Icon-Logo-PNG-Background.png',
                            ),
                            fit: BoxFit.contain,
                          ),
                          allowRotation: false,
                          tag: valueOrDefault<String>(
                            imageUrl,
                            'https://www.pngplay.com/wp-content/uploads/8/Upload-Icon-Logo-PNG-Background.png$index',
                          ),
                          useHeroAnimation: true,
                        ),
                      ),
                    );
                  },
                  child: Hero(
                    tag: valueOrDefault<String>(
                      imageUrl,
                      'https://www.pngplay.com/wp-content/uploads/8/Upload-Icon-Logo-PNG-Background.png$index',
                    ),
                    transitionOnUserGestures: true,
                    child: Image.network(
                      valueOrDefault<String>(
                        imageUrl,
                        'https://www.pngplay.com/wp-content/uploads/8/Upload-Icon-Logo-PNG-Background.png',
                      ),
                      width: double.infinity,
                      height: 240,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
            Align(
              alignment: AlignmentDirectional(0.0, 1.0),
              child: Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: smooth_page_indicator.SmoothPageIndicator(
                  controller: _model.pageViewController ??=
                      PageController(initialPage: max(0, min(0, totalCount - 1))),
                  count: totalCount,
                  axisDirection: Axis.horizontal,
                  onDotClicked: (i) async {
                    await _model.pageViewController!.animateToPage(
                      i,
                      duration: Duration(milliseconds: 500),
                      curve: Curves.ease,
                    );
                    safeSetState(() {});
                  },
                  effect: smooth_page_indicator.SlideEffect(
                    spacing: 8.0,
                    radius: 8.0,
                    dotWidth: 8.0,
                    dotHeight: 8.0,
                    dotColor: Colors.white.withOpacity(0.5),
                    activeDotColor: _primaryGreen,
                    paintStyle: PaintingStyle.fill,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, ReportingsRecord record) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            color: Colors.black.withOpacity(0.06),
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          TranslatableText(
            text: record.title,
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),

          SizedBox(height: 8),

          // Author
          if (record.authorRef != null)
            StreamBuilder<UsersRecord>(
              stream: UsersRecord.getDocument(record.authorRef!),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return SizedBox(height: 24);
                final author = snapshot.data!;
                return GestureDetector(
                  onTap: () => context.pushNamed(
                    PublicProfileWidget.routeName,
                    queryParameters: {
                      'userRef': serializeParam(
                        record.authorRef,
                        ParamType.DocumentReference,
                      ),
                    }.withoutNulls,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: _tagBg,
                        backgroundImage: NetworkImage(
                          valueOrDefault<String>(
                            author.photoUrl,
                            'https://ui-avatars.com/api/?name=User&background=2D6A4F&color=fff',
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        valueOrDefault<String>(author.displayName, '-'),
                        style: GoogleFonts.readexPro(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

          SizedBox(height: 10),

          // Category badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _tagBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              record.dropdownReport,
              style: GoogleFonts.readexPro(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _primaryGreen,
              ),
            ),
          ),

          SizedBox(height: 12),

          // Description
          TranslatableText(
            text: record.description,
            style: GoogleFonts.readexPro(
              fontSize: 14,
              color: Color(0xFF6B7280),
              height: 1.5,
            ),
          ),

          SizedBox(height: 16),

          // Like & Comment actions
          Row(
            children: [
              _buildLikeButton(record),
              SizedBox(width: 10),
              _buildCommentButton(record),
            ],
          ),

          // Comment input (shown when toggled)
          if (_model.showComment) ...[
            SizedBox(height: 16),
            _buildCommentInput(context),
          ],
        ],
      ),
    );
  }

  Widget _buildLikeButton(ReportingsRecord record) {
    final liked = record.likes.contains(currentUserReference);
    return InkWell(
      onTap: () async {
        unawaited(() async {
          // Toggle like + sync num_likes counter. Bonus points for the post
          // author are awarded server-side by the `onReportingLikeChange`
          // Cloud Function, triggered by this very write — never client-side,
          // since a client can't be trusted to award points to another
          // user's account.
          await widget.refReportings!.update({
            ...mapToFirestore({
              'likes': liked
                  ? FieldValue.arrayRemove([currentUserReference])
                  : FieldValue.arrayUnion([currentUserReference]),
              'num_likes': FieldValue.increment(liked ? -1 : 1),
            }),
          });
        }());
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: liked ? const Color(0xFFEF4444).withOpacity(0.12) : _tagBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              liked ? Icons.favorite : Icons.favorite_border,
              color: liked ? const Color(0xFFEF4444) : const Color(0xFF6B7280),
              size: 20,
            ),
            SizedBox(width: 6),
            Text(
              formatNumber(record.likes.length, formatType: FormatType.compact),
              style: GoogleFonts.readexPro(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: liked ? const Color(0xFFEF4444) : const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentButton(ReportingsRecord record) {
    return InkWell(
      onTap: () {
        _model.showComment = !_model.showComment;
        safeSetState(() {});
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: _tagBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(Icons.chat_bubble_outline, color: Color(0xFF6B7280), size: 20),
            SizedBox(width: 6),
            Text(
              formatNumber(record.numComment, formatType: FormatType.compact),
              style: GoogleFonts.readexPro(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentInput(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _model.textFieldCommentTextController,
            focusNode: _model.textFieldCommentFocusNode,
            autofocus: true,
            decoration: InputDecoration(
              hintText: FFLocalizations.of(context).getText('detail_add_comment'),
              hintStyle: GoogleFonts.readexPro(
                fontSize: 14,
                color: Color(0xFF9CA3AF),
              ),
              filled: true,
              fillColor: _lightBg,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: _primaryGreen, width: 1.5),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
            style: GoogleFonts.readexPro(fontSize: 14, color: Color(0xFF1A1A1A)),
            validator: _model.textFieldCommentTextControllerValidator.asValidator(context),
          ),
        ),
        GestureDetector(
          onTap: () async {
            await CommentsRecord.createDoc(widget.refReportings!).set({
              ...createCommentsRecordData(
                text: _model.textFieldCommentTextController.text,
                userRef: currentUserReference,
              ),
              ...mapToFirestore({
                'created_time': FieldValue.serverTimestamp(),
              }),
            });
            await widget.refReportings!.update({
              ...mapToFirestore({
                'num_comment': FieldValue.increment(1),
              }),
            });
            safeSetState(() {
              _model.textFieldCommentTextController?.clear();
            });
          },
          child: Container(
            height: 50,
            width: 72,
            decoration: BoxDecoration(
              color: _primaryGreen,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              FFLocalizations.of(context).getText('detail_post_btn'),
              style: GoogleFonts.readexPro(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommentsSection(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            color: Colors.black.withOpacity(0.06),
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            FFLocalizations.of(context).getText('detail_comments_title'),
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          SizedBox(height: 12),
          StreamBuilder<List<CommentsRecord>>(
            stream: queryCommentsRecord(
              parent: widget.refReportings,
              queryBuilder: (q) => q.orderBy('created_time', descending: true),
            ),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                      strokeWidth: 2,
                    ),
                  ),
                );
              }
              final comments = snapshot.data!;
              if (comments.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      FFLocalizations.of(context).getText('detail_no_comments'),
                      style: GoogleFonts.readexPro(
                        fontSize: 14,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: EdgeInsets.zero,
                primary: false,
                shrinkWrap: true,
                itemCount: comments.length,
                separatorBuilder: (_, __) => SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildCommentItem(context, comments[index]);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(BuildContext context, CommentsRecord comment) {
    return StreamBuilder<UsersRecord>(
      stream: UsersRecord.getDocument(comment.userRef!),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(
            height: 40,
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                strokeWidth: 2,
              ),
            ),
          );
        }
        final user = snapshot.data!;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage(
                valueOrDefault<String>(
                  user.photoUrl,
                  'https://ui-avatars.com/api/?name=User&background=2D6A4F&color=fff',
                ),
              ),
              backgroundColor: _tagBg,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _lightBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          valueOrDefault<String>(user.displayName, '-'),
                          style: GoogleFonts.readexPro(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        SizedBox(height: 4),
                        TranslatableText(
                          text: valueOrDefault<String>(comment.text, '-'),
                          style: GoogleFonts.readexPro(
                            fontSize: 13,
                            color: Color(0xFF6B7280),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    valueOrDefault<String>(
                      dateTimeFormat(
                        "relative",
                        comment.createdTime,
                        locale: FFLocalizations.of(context).languageCode,
                      ),
                      '-',
                    ),
                    style: GoogleFonts.readexPro(
                      fontSize: 11,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _VideoPlayerTile extends StatefulWidget {
  const _VideoPlayerTile({super.key, required this.videoUrl});

  final String videoUrl;

  @override
  State<_VideoPlayerTile> createState() => _VideoPlayerTileState();
}

class _VideoPlayerTileState extends State<_VideoPlayerTile> {
  VideoPlayerController? _controller;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) => setState(() {}))
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    return GestureDetector(
      onTap: () => setState(() => _showControls = !_showControls),
      child: Container(
        width: double.infinity,
        height: 240,
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (controller.value.isInitialized)
              AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              )
            else
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            if (controller.value.isInitialized && _showControls) ...[
              GestureDetector(
                onTap: () => setState(() {
                  controller.value.isPlaying
                      ? controller.pause()
                      : controller.play();
                }),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    controller.value.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: VideoProgressIndicator(
                  controller,
                  allowScrubbing: true,
                  padding: const EdgeInsets.all(8),
                  colors: const VideoProgressColors(
                    playedColor: Color(0xFF2D6A4F),
                    bufferedColor: Colors.white38,
                    backgroundColor: Colors.white24,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
