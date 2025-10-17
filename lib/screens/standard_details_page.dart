import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:io';
import '../models/standard_model.dart';
import '../providers/standards_provider.dart';
import '../widgets/custom_app_bar.dart';

class StandardDetailsPage extends StatefulWidget {
  final StandardModel standard;

  const StandardDetailsPage({super.key, required this.standard});

  @override
  State<StandardDetailsPage> createState() => _StandardDetailsPageState();
}

class _StandardDetailsPageState extends State<StandardDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite() async {
    final standardsProvider = context.read<StandardsProvider>();
    final newFavoriteStatus = !widget.standard.isFavorite;

    final success = await standardsProvider.toggleFavorite(
      widget.standard.id,
      newFavoriteStatus,
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newFavoriteStatus
                ? 'تمت إضافة المعيار إلى المفضلة'
                : 'تمت إزالة المعيار من المفضلة',
          ),
          backgroundColor: newFavoriteStatus ? Colors.green : Colors.orange,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ أثناء تحديث المفضلة'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _shareStandard() async {
    // In a real implementation, this would share the standard
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تمت مشاركة المعيار'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _downloadPdf() async {
    if (widget.standard.fileUrl == null || widget.standard.fileUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يوجد ملف PDF متاح'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      );

      // Download the PDF file
      final dio = Dio();
      final tempDir = await getTemporaryDirectory();
      final fileName = '${widget.standard.code}_${widget.standard.name}.pdf';
      final filePath = '${tempDir.path}/$fileName';

      await dio.download(widget.standard.fileUrl!, filePath);

      // Close loading indicator
      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تحميل الملف: $fileName'),
          backgroundColor: Colors.green,
        ),
      );

      // Ask user if they want to open the file
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('فتح الملف'),
            content: const Text('هل تريد فتح ملف PDF المحمل؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await OpenFile.open(filePath);
                },
                child: const Text('فتح'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      // Close loading indicator
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في تحميل الملف: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _generateAndSavePdf() async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      );

      // Create a PDF document
      final pdf = pw.Document();

      // Add content to the PDF
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              children: [
                pw.Text(
                  widget.standard.name,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  widget.standard.description ?? '',
                  style: const pw.TextStyle(fontSize: 16),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  widget.standard.explanation ?? 'لا توجد تفاصيل متاحة',
                  style: const pw.TextStyle(fontSize: 14),
                  textAlign: pw.TextAlign.justify,
                ),
              ],
            );
          },
        ),
      );

      // Save the PDF to a file
      final tempDir = await getTemporaryDirectory();
      final fileName =
          '${widget.standard.code}_${widget.standard.name}_generated.pdf';
      final filePath = '${tempDir.path}/$fileName';

      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      // Close loading indicator
      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم إنشاء الملف: $fileName'),
          backgroundColor: Colors.green,
        ),
      );

      // Ask user if they want to open the file
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('فتح الملف'),
            content: const Text('هل تريد فتح ملف PDF المنشأ؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await OpenFile.open(filePath);
                },
                child: const Text('فتح'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      // Close loading indicator
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في إنشاء الملف: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.standard.name,
        onBack: () => Navigator.of(context).pop(),
        actions: [
          IconButton(
            icon: Icon(
              widget.standard.isFavorite ? Icons.star : Icons.star_border,
              color: widget.standard.isFavorite ? Colors.yellow : null,
            ),
            onPressed: _toggleFavorite,
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareStandard,
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _downloadPdf,
          ),
        ],
      ),
      body: DefaultTabController(
        length: 5,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1F2937),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.standard.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.standard.description ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFFD1D5DB),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Add a button to generate PDF
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _generateAndSavePdf,
                          icon: const Icon(Icons.download, color: Colors.white),
                          label: const Text(
                            'حفظ كـ PDF',
                            style: TextStyle(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE5AF24),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                delegate: _SliverAppBarDelegate(
                  TabBar(
                    controller: _tabController,
                    indicatorColor: const Color(0xFFE5AF24),
                    labelColor: const Color(0xFF1F2937),
                    unselectedLabelColor: const Color(0xFF9CA3AF),
                    isScrollable: true,
                    tabs: const [
                      Tab(text: '🧾 الشرح', icon: Icon(Icons.info_outline)),
                      Tab(text: '⚙️ الأجهزة والأدوات', icon: Icon(Icons.build)),
                      Tab(
                          text: '📐 الحسابات والمعادلات',
                          icon: Icon(Icons.calculate)),
                      Tab(
                          text: '🎥 الفيديوهات والصور',
                          icon: Icon(Icons.video_library)),
                      Tab(
                          text: '🧠 ملاحظات ونصائح',
                          icon: Icon(Icons.lightbulb)),
                    ],
                  ),
                ),
                pinned: true,
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              // Explanation tab
              _ExplanationTab(standard: widget.standard),
              // Equipment tab
              _EquipmentTab(standard: widget.standard),
              // Calculations tab
              _CalculationsTab(standard: widget.standard),
              // Media tab
              _MediaTab(standard: widget.standard),
              // Notes tab
              _NotesTab(standard: widget.standard),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

// Explanation Tab
class _ExplanationTab extends StatelessWidget {
  final StandardModel standard;

  const _ExplanationTab({required this.standard});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Video explanation section
          if (standard.videos != null && standard.videos!.isNotEmpty) ...[
            const Text(
              'شرح فيديو',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 16),
            _VideoPlayerWidget(videoUrl: standard.videos!.first),
            const SizedBox(height: 24),
          ],
          // Detailed explanation sections
          const Text(
            'الشرح التفصيلي',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            standard.explanation ?? 'لا توجد تفاصيل متاحة',
            style: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 24),
          // Objectives section
          const Text(
            'الهدف من الاختبار',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'يهدف هذا الاختبار إلى تحديد خصائص المادة وسلوكها تحت ظروف مختلفة لضمان الجودة والأمان في الاستخدام.',
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 24),
          // When to use section
          const Text(
            'متى يُستخدم',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'يُستخدم هذا الاختبار في الحالات التالية:\n• عند استلام مواد جديدة\n• قبل بدء عمليات الإنتاج\n• عند وجود شك في جودة المواد\n• بشكل دوري لضمان الجودة المستمرة',
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 24),
          // Field implementation steps
          const Text(
            'خطوات التنفيذ الميداني',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '1. تحضير الموقع والتحقق من الأمان\n2. تجهيز العينات وفقاً للمواصفات\n3. إعداد الأجهزة والمعدات المطلوبة\n4. تنفيذ الاختبار وتسجيل النتائج\n5. تحليل البيانات وتقييم النتائج',
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 24),
          // Laboratory implementation steps
          const Text(
            'خطوات التنفيذ المخبري',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '1. استقبال العينات والتحقق من توافقها مع المواصفات\n2. تخزين العينات في ظروف مناسبة\n3. إجراء الاختبارات المطلوبة باستخدام المعدات الدقة\n4. تسجيل النتائج وتحليلها\n5. إعداد التقارير وإصدار الشهادات',
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }
}

// Video Player Widget
class _VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;

  const _VideoPlayerWidget({required this.videoUrl});

  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  bool _isYouTubeVideo = false;
  String? _youtubeVideoId;

  @override
  void initState() {
    super.initState();
    // Check if the URL is a YouTube video
    _isYouTubeVideo = _isYouTubeUrl(widget.videoUrl);
    if (_isYouTubeVideo) {
      _youtubeVideoId = _extractYouTubeId(widget.videoUrl);
    }
    _initializePlayer();
  }

  bool _isYouTubeUrl(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  String? _extractYouTubeId(String url) {
    if (url.contains('youtube.com/watch')) {
      final uri = Uri.parse(url);
      return uri.queryParameters['v'];
    } else if (url.contains('youtu.be')) {
      final uri = Uri.parse(url);
      return uri.pathSegments.isNotEmpty ? uri.pathSegments[0] : null;
    }
    return null;
  }

  Future<void> _initializePlayer() async {
    // For YouTube videos, we don't need to initialize anything special
    if (_isYouTubeVideo) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      // Validate URL format
      if (widget.videoUrl.isEmpty ||
          (!widget.videoUrl.startsWith('http://') &&
              !widget.videoUrl.startsWith('https://'))) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = 'رابط الفيديو غير صالح';
        });
        return;
      }

      // Try to determine video type from URL
      late VideoPlayerController controller;

      // For better compatibility, we'll try different approaches
      try {
        controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoUrl),
          httpHeaders: {
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
          },
        );
      } catch (e) {
        // Fallback to the older method
        controller = VideoPlayerController.network(widget.videoUrl);
      }

      _videoPlayerController = controller;

      // Add a timeout to prevent hanging
      await _videoPlayerController!.initialize().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('انتهت مهلة تحميل الفيديو');
        },
      );

      if (!mounted) return;

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: false,
        looping: false,
        aspectRatio: _videoPlayerController!.value.aspectRatio,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error,
                  color: Colors.red,
                  size: 40,
                ),
                const SizedBox(height: 10),
                Text(
                  'خطأ في تحميل الفيديو: $errorMessage',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
        additionalOptions: (context) {
          return [
            // Add options for playback speed, looping, etc.
          ];
        },
      );

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      String errorMessage = e.toString().replaceAll('Exception:', '').trim();

      // Provide more user-friendly error messages
      if (errorMessage.contains('timeout') ||
          errorMessage.contains('Timeout')) {
        errorMessage =
            'انتهت مهلة الاتصال. تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';
      } else if (errorMessage.contains('404') ||
          errorMessage.contains('not found')) {
        errorMessage =
            'لم يتم العثور على ملف الفيديو. قد يكون الرابط غير صحيح.';
      } else if (errorMessage.contains('format') ||
          errorMessage.contains('codec')) {
        errorMessage = 'تنسيق الفيديو غير مدعوم. جرب ملف فيديو بتنسيق مختلف.';
      } else if (errorMessage.isEmpty) {
        errorMessage = 'حدث خطأ غير معروف أثناء تحميل الفيديو.';
      }

      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = errorMessage;
      });
    }
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // If it's a YouTube video, show embedded player using WebView
    if (_isYouTubeVideo && _youtubeVideoId != null) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: WebViewWidget(
            controller: WebViewController()
              ..loadRequest(
                Uri.parse('https://www.youtube.com/embed/$_youtubeVideoId'),
              ),
          ),
        ),
      );
    }

    // If it's a YouTube video but we couldn't extract the ID
    if (_isYouTubeVideo) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: const Color(0xFFE5E7EB),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 40,
              ),
              const SizedBox(height: 10),
              const Text(
                'خطأ في تحميل فيديو يوتيوب',
                style: TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _initializePlayer,
                child: const Text('إعادة المحاولة'),
              ),
              const SizedBox(height: 5),
              TextButton(
                onPressed: () async {
                  final Uri url = Uri.parse(widget.videoUrl);
                  if (await launchUrl(url)) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('جارٍ فتح الفيديو في المتصفح'),
                      ),
                    );
                  } else {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تعذر فتح الفيديو في المتصفح'),
                      ),
                    );
                  }
                },
                child: const Text(
                  'فتح في المتصفح',
                  style: TextStyle(
                    color: Color(0xFFE5AF24),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_isLoading) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: const Color(0xFFE5E7EB),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 10),
              Text('جارٍ تحميل الفيديو...'),
            ],
          ),
        ),
      );
    }

    if (_hasError) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: const Color(0xFFE5E7EB),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 40,
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'خطأ في تحميل الفيديو: $_errorMessage',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _initializePlayer,
                child: const Text('إعادة المحاولة'),
              ),
              const SizedBox(height: 5),
              TextButton(
                onPressed: () async {
                  // Offer to open in external browser
                  final Uri url = Uri.parse(widget.videoUrl);
                  if (await launchUrl(url)) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('جارٍ فتح الفيديو في المتصفح'),
                      ),
                    );
                  } else {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تعذر فتح الفيديو في المتصفح'),
                      ),
                    );
                  }
                },
                child: const Text(
                  'فتح في المتصفح',
                  style: TextStyle(
                    color: Color(0xFFE5AF24),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_chewieController == null) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: const Color(0xFFE5E7EB),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text('غير قادر على تحميل مشغل الفيديو'),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Chewie(
        controller: _chewieController!,
      ),
    );
  }
}

// Equipment Tab
class _EquipmentTab extends StatelessWidget {
  final StandardModel standard;

  const _EquipmentTab({required this.standard});

  @override
  Widget build(BuildContext context) {
    if (standard.equipment == null || standard.equipment!.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد معلومات عن الأجهزة والأدوات',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF6B7280),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: standard.equipment!.length,
      itemBuilder: (context, index) {
        final equipment = standard.equipment![index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Equipment image placeholder
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.build,
                        size: 40,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Equipment details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            equipment.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            equipment.description,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF374151),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Specifications section
                const Text(
                  'المواصفات:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  equipment.specifications,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 16),
                // Demo video
                if (standard.videos != null && standard.videos!.isNotEmpty) ...[
                  const Text(
                    'فيديو توضيحي قصير:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _VideoPlayerWidget(videoUrl: standard.videos!.first),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// Calculations Tab
class _CalculationsTab extends StatefulWidget {
  final StandardModel standard;

  const _CalculationsTab({required this.standard});

  @override
  State<_CalculationsTab> createState() => _CalculationsTabState();
}

class _CalculationsTabState extends State<_CalculationsTab> {
  final List<Map<String, TextEditingController>> _inputControllers = [];

  @override
  void initState() {
    super.initState();
    // Initialize controllers for each calculation
    if (widget.standard.calculations != null) {
      for (var i = 0; i < widget.standard.calculations!.length; i++) {
        final calculation = widget.standard.calculations![i];
        final inputs = <String, TextEditingController>{};
        for (var variable in calculation.variables) {
          inputs[variable.symbol] = TextEditingController();
        }
        _inputControllers.add(inputs);
      }
    }
  }

  @override
  void dispose() {
    // Dispose all controllers
    for (var controllerMap in _inputControllers) {
      for (var controller in controllerMap.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.standard.calculations == null ||
        widget.standard.calculations!.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد معادلات متاحة',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF6B7280),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.standard.calculations!.length,
      itemBuilder: (context, index) {
        final calculation = widget.standard.calculations![index];
        final inputs = _inputControllers[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  calculation.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  calculation.description,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'المعادلة: ${calculation.equation}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontFamily: 'monospace',
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'نموذج إدخال بيانات تفاعلي:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 12),
                ...calculation.variables.map((variable) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: inputs[variable.symbol],
                      decoration: InputDecoration(
                        labelText: '${variable.symbol} - ${variable.meaning}',
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  );
                }).toList(),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // In a real implementation, this would calculate the result
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم حساب النتيجة'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F2937),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'احسب النتيجة',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Media Tab
class _MediaTab extends StatefulWidget {
  final StandardModel standard;

  const _MediaTab({required this.standard});

  @override
  State<_MediaTab> createState() => _MediaTabState();
}

class _MediaTabState extends State<_MediaTab> {
  List<bool> _imageLoadingStates = [];

  @override
  void initState() {
    super.initState();
    if (widget.standard.images != null) {
      _imageLoadingStates =
          List.generate(widget.standard.images!.length, (index) => false);
    }
  }

  Future<void> _downloadImage(String imageUrl, int index) async {
    try {
      setState(() {
        _imageLoadingStates[index] = true;
      });

      // Download the image
      final dio = Dio();
      final tempDir = await getTemporaryDirectory();
      final fileName = 'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = '${tempDir.path}/$fileName';

      await dio.download(imageUrl, filePath);

      setState(() {
        _imageLoadingStates[index] = false;
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تحميل الصورة: $fileName'),
          backgroundColor: Colors.green,
        ),
      );

      // Ask user if they want to open the file
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('فتح الصورة'),
            content: const Text('هل تريد فتح الصورة المحملة؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await OpenFile.open(filePath);
                },
                child: const Text('فتح'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      setState(() {
        _imageLoadingStates[index] = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في تحميل الصورة: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasVideos =
        widget.standard.videos != null && widget.standard.videos!.isNotEmpty;
    final hasImages =
        widget.standard.images != null && widget.standard.images!.isNotEmpty;

    if (!hasVideos && !hasImages) {
      return _buildEmptyState('لا توجد فيديوهات أو صور متاحة');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasVideos) ...[
            const Text(
              'فيديوهات شرح عملية',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 16 / 9,
              ),
              itemCount: widget.standard.videos!.length,
              itemBuilder: (context, index) {
                final videoUrl = widget.standard.videos![index];
                return _VideoPlayerWidget(videoUrl: videoUrl);
              },
            ),
            const SizedBox(height: 24),
          ],
          if (hasImages) ...[
            const Text(
              'صور من الميدان',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1,
              ),
              itemCount: widget.standard.images!.length,
              itemBuilder: (context, index) {
                final imageUrl = widget.standard.images![index];
                return Column(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes !=
                                        null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.broken_image,
                                    color: Colors.grey[400],
                                    size: 40,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'غير قادر على تحميل الصورة',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _downloadImage(imageUrl, index),
                        child: _imageLoadingStates.isNotEmpty &&
                                _imageLoadingStates.length > index &&
                                _imageLoadingStates[index]
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : const Text(
                                'تحميل',
                                style: TextStyle(fontSize: 12),
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

// Notes Tab
class _NotesTab extends StatelessWidget {
  final StandardModel standard;

  const _NotesTab({required this.standard});

  @override
  Widget build(BuildContext context) {
    if (standard.notes == null || standard.notes!.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد ملاحظات أو نصائح متاحة',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF6B7280),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: standard.notes!.length,
      itemBuilder: (context, index) {
        final note = standard.notes![index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: note.warning != null
              ? const Color(0xFFFFF3E0)
              : const Color(0xFFE8F5E9),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  note.warning != null ? Icons.warning : Icons.lightbulb,
                  color: note.warning != null ? Colors.orange : Colors.green,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    note.warning ?? note.tip ?? '',
                    style: TextStyle(
                      fontSize: 16,
                      color: note.warning != null
                          ? const Color(0xFFE65100)
                          : const Color(0xFF1B5E20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
