import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

enum _DocType {
  doc(AppColors.newPrimaryColor),
  pdf(AppColors.errorColor),
  jpg(AppColors.verifyColor);

  const _DocType(this.color);
  final Color color;
}

class _DocFile {
  const _DocFile(this.name, this.type);
  final String name;
  final _DocType type;
}

class _DocSection {
  const _DocSection(this.date, this.files);
  final String date;
  final List<_DocFile> files;
}

class _MediaSection {
  const _MediaSection(this.date, this.images);
  final String date;
  final List<String> images;
}

class DocumentsMediaScreen extends StatefulWidget {
  const DocumentsMediaScreen({super.key});

  @override
  State<DocumentsMediaScreen> createState() => _DocumentsMediaScreenState();
}

class _DocumentsMediaScreenState extends State<DocumentsMediaScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController =
      TabController(length: 2, vsync: this);

  // Static data for now — swap for the documents/media API when wired.
  static const List<_DocSection> _docSections = [
    _DocSection('Today', [
      _DocFile('Rental documents.doc', _DocType.doc),
      _DocFile('Rental documents.pdf', _DocType.pdf),
      _DocFile('Rental documents.jpg', _DocType.jpg),
    ]),
    _DocSection('Friday, 15 May', [
      _DocFile('Rental documents.doc', _DocType.doc),
      _DocFile('Rental documents.pdf', _DocType.pdf),
      _DocFile('Rental documents.jpg', _DocType.jpg),
    ]),
  ];

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).profileMenuDocumentsMedia,
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: AppColors.primaryText,
            indicatorWeight: 2,
            dividerColor: Colors.transparent,
            labelColor: AppColors.primaryText,
            unselectedLabelColor: AppColors.subTextColor,
            labelStyle: AppTextStyleSU.semiBold16(AppColors.primaryText),
            unselectedLabelStyle:
                AppTextStyleSU.regular16(AppColors.subTextColor),
            tabs: const [Tab(text: 'Documents'), Tab(text: 'Media')],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_documentsTab(), _mediaTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(top: 24.h, bottom: 16.h),
      child: Text(
        title,
        style: AppTextStyleSU.semiBold16(AppColors.subTextColor),
      ),
    );
  }

  Widget _documentsTab() {
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h),
      children: [
        for (final section in _docSections) ...[
          _sectionTitle(section.date),
          for (final file in section.files) _DocTile(file: file),
        ],
      ],
    );
  }

  Widget _mediaTab() {
    final pool = List<String>.from(tempImage);
    final sections = [
      _MediaSection(
        'Today',
        List.generate(5, (i) => pool[i % pool.length]),
      ),
      _MediaSection(
        'Friday, 15 May',
        List.generate(8, (i) => pool[(i + 2) % pool.length]),
      ),
    ];
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h),
      children: [
        for (final section in sections) ...[
          _sectionTitle(section.date),
          GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: 3.w,
            crossAxisSpacing: 3.w,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final image in section.images)
                Image.asset(image, fit: BoxFit.cover),
            ],
          ),
        ],
      ],
    );
  }
}

class _DocTile extends StatelessWidget {
  const _DocTile({required this.file});

  final _DocFile file;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: file.type.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: SvgIcon(
              assetPath: ImagePath.documentsVault,
              color: file.type.color,
              height: 24.h,
              width: 24.w,
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: Text(
              file.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyleSU.regular18(AppColors.primaryText),
            ),
          ),
        ],
      ),
    );
  }
}
