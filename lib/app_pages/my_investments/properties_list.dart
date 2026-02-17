import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/utils/image_path.dart';

class PropertiesList extends StatelessWidget {
  const PropertiesList({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          flexibleSpace: Row(
            children: [
              IconButton(
                icon: Padding(
                  padding: EdgeInsets.only(left: 4.0, bottom: 4.0),
                  child: SvgPicture.asset(
                    ImagePath.backThemeIcon,
                    height: 40.h,
                    width: 40.w,
                  ),
                ),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
              ),
              SvgPicture.string(
                '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21 18.7489V26.9989M27 20.9989V29.2489M27.503 32.7479L32.378 30.3099C32.759 30.1199 33 29.7299 33 29.3039V16.8189C33 15.9829 32.12 15.4389 31.372 15.8129L27.503 17.7469C27.3469 17.8254 27.1747 17.8662 27 17.8662C26.8253 17.8662 26.6531 17.8254 26.497 17.7469L21.503 15.2509C21.3467 15.1732 21.1745 15.1328 21 15.1328C20.8255 15.1328 20.6533 15.1732 20.497 15.2509L15.622 17.6879C15.4355 17.7818 15.2787 17.9255 15.1689 18.1031C15.0591 18.2806 15.0006 18.4852 15 18.6939V31.1789C15 32.0149 15.88 32.5589 16.628 32.1849L20.497 30.2509C20.6531 30.1725 20.8253 30.1316 21 30.1316C21.1747 30.1316 21.3469 30.1725 21.503 30.2509L26.497 32.7479C26.814 32.9059 27.187 32.9059 27.503 32.7479Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              ),
            ],
          ),
        ),
        body: Column(children: []),
      ),
    );
  }
}
