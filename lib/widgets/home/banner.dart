import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/ui_values.dart';
import '../../models/banner/banner_model.dart';

class BannerCarousel extends StatefulWidget {
  final List<BannerModel> banners;
  const BannerCarousel({required this.banners});

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  int activeIndex = 0;

  void _handleBannerTap(BannerModel banner) {
    if (banner.linkValue == null || banner.linkValue!.isEmpty) {
      return;
    }

    switch (banner.type) {
      case 'product':
        final productId = int.tryParse(banner.linkValue!);
        if (productId != null) {
          context.pushNamed('product-detail-page', pathParameters: {
            'id': productId.toString(),
          });
        }
        break;

      case 'product_search':
        context.pushNamed('search-page', queryParameters: {
          'query': banner.linkValue!,
        });
        break;

      case 'category':
        final categoryId = int.tryParse(banner.linkValue!);
        if (categoryId != null) {
          context.pushNamed('search-page', queryParameters: {
            'query': '',
            'categoryId': categoryId.toString(),
            if (banner.linkDisplayName != null) 
              'categoryName': banner.linkDisplayName!,
          });
        }
        break;

      case 'external_url':
        _launchURL(banner.linkValue!);
        break;

      case 'none':
      default:
        break;
    }
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: widget.banners.length,
          itemBuilder: (context, index, realIndex) {
            final banner = widget.banners[index];
            return GestureDetector(
              onTap: () => _handleBannerTap(banner),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    banner.imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
            );
          },
          options: CarouselOptions(
            height: 160,
            viewportFraction: 1.0,
            enableInfiniteScroll: true,
            enlargeCenterPage: false,
            autoPlay: true,
            onPageChanged: (index, reason) =>
                setState(() => activeIndex = index),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedSmoothIndicator(
          activeIndex: activeIndex,
          count: widget.banners.length,
          effect: ExpandingDotsEffect(
            dotHeight: 8,
            dotWidth: 8,
            activeDotColor: AppColor.primaryColor,
            dotColor: AppColor.primaryColor.withOpacity(0.3),
          ),
        ),
      ],
    );
  }
}