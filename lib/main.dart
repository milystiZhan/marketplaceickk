import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const double _designWidth = 375;
const double _designFrameHeight = 782;
const double _contentHeight =
    879; // второй ряд карточек продолжается ниже видимой области Figma

const Color _background = Color(0xFF090908);
const Color _surface = Color(0xFF27262A);
const Color _orange = Color(0xFFE25532);
const Color _locationOrange = Color(0xFFDD4E2A);
const Color _sliderOrange = Color(0xFFFF6139);
const Color _mutedText = Color(0xFF9F9F9F);

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Используем системную строку состояния Android вместо нарисованной копии
  // из Figma. Edge-to-edge оставляет координаты холста привязанными к
  // верхнему краю экрана, а системные индикаторы отображаются поверх фона.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: _background,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: _background,
    ),
  );

  runApp(const MarketplaceApp());
}

class MarketplaceApp extends StatelessWidget {
  const MarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DZ_1 — Marketplace',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: TextScaler.noScaling),
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _background,
        fontFamily: 'Involve',
        useMaterial3: false,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _favorites = <String>{};
  final PageController _bannerController = PageController();
  Timer? _bannerTimer;
  int _bannerPage = 0;

  static const List<_Product> _allProducts = <_Product>[
    _Product(
      id: 'beats-1',
      title: 'Наушники Beats by Dre',
      price: '400 000 ₩',
      priceWidth: 56,
      dealLeft: 70,
      dealWidth: 44,
      image: 'assets/images/headphones_large.jpg',
    ),
    _Product(
      id: 'prada-1',
      title: 'Очки Prada',
      price: '80 000 ₩',
      priceWidth: 50,
      dealLeft: 64,
      dealWidth: 44,
      image: 'assets/images/glasses_large.jpg',
    ),
    _Product(
      id: 'beats-2',
      title: 'Наушники Beats by Dre',
      price: '400 000 ₩',
      priceWidth: 56,
      dealLeft: 70,
      dealWidth: 44,
      image: 'assets/images/headphones_large.jpg',
    ),
    _Product(
      id: 'prada-2',
      title: 'Очки Prada',
      price: '80 000 ₩',
      priceWidth: 50,
      dealLeft: 64,
      dealWidth: 44,
      image: 'assets/images/glasses_large.jpg',
    ),
  ];

  List<_Product> get _visibleProducts {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _allProducts;
    return _allProducts
        .where((product) => product.title.toLowerCase().contains(query))
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    // Автоматически переключаем рекламные баннеры раз в 7 секунд.
    _bannerTimer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      final nextPage = (_bannerPage + 1) % 2;
      _bannerController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              fontFamily: 'Involve',
              color: Color(0xFFF5F5F5),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: _surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / _designWidth;
          final frameViewportHeight = _designFrameHeight * scale;
          final viewportHeight = math
              .min(constraints.maxHeight, frameViewportHeight)
              .toDouble();

          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: constraints.maxWidth,
              height: viewportHeight,
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: _contentHeight * scale,
                  child: FittedBox(
                    fit: BoxFit.fill,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: _designWidth,
                      height: _contentHeight,
                      child: _buildDesignCanvas(),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDesignCanvas() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: ColoredBox(color: _background)),
        _buildLocationBlock(),
        _buildSearchBar(),
        _buildBanner(),
        _buildSliderIndicator(),
        _buildCategoriesHeader(),
        ..._buildCategoryItems(),
        _buildRecommendationsHeader(),
        ..._buildProductCards(),
      ],
    );
  }

  Widget _buildLocationBlock() {
    return Stack(
      children: [
        Positioned(
          left: 24,
          top: 59,
          width: 40,
          height: 40,
          child: GestureDetector(
            onTap: () => _showMessage('Ваш город: Сеул'),
            child: Container(
              decoration: const BoxDecoration(
                color: _locationOrange,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.location_on_outlined,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
        Positioned(
          left: 76,
          top: 71,
          width: 101,
          height: 16,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text.rich(
              const TextSpan(
                children: [
                  TextSpan(text: 'Ваш город: '),
                  TextSpan(
                    text: 'Сеул',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.white,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: const TextStyle(
                fontFamily: 'Involve',
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1,
              ),
            ),
          ),
        ),
        Positioned(
          left: 320,
          top: 67,
          width: 24,
          height: 24,
          child: GestureDetector(
            onTap: () => _showMessage('Уведомлений пока нет'),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Positioned(
      left: 24,
      top: 114,
      width: 320,
      height: 40,
      child: Container(
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            const Positioned(
              left: 14,
              top: 10,
              width: 20,
              height: 20,
              child: Icon(Icons.search, color: Colors.white, size: 20),
            ),
            Positioned(
              left: 46,
              // На сравнительном скриншоте placeholder оказался примерно
              // на 10 px выше Figma после нормализации ширины. Сдвигаем
              // поле вниз на 9 design px, не меняя позицию лупы и фона.
              top: 16,
              width: 131,
              height: 26,
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                cursorColor: _orange,
                cursorHeight: 12,
                textAlignVertical: TextAlignVertical.center,
                style: const TextStyle(
                  fontFamily: 'Involve',
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  height: 1,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: 'Введите название товара',
                  hintStyle: TextStyle(
                    fontFamily: 'Involve',
                    color: _mutedText,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Positioned(
      left: 24,
      top: 173,
      width: 321,
      height: 105,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Directionality(
          // Фиксируем LTR-направление карусели независимо от локали Android.
          // Это не меняет координаты элементов внутри самого баннера.
          textDirection: TextDirection.ltr,
          child: PageView.builder(
            controller: _bannerController,
            reverse: false,
            itemCount: 2,
            onPageChanged: (page) {
              setState(() => _bannerPage = page);
            },
            itemBuilder: (context, index) => _buildBannerSlide(index),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerSlide(int index) {
    // Пока используем один и тот же макет дважды.
    // Позже каждый слайд можно заменить отдельным рекламным изображением и текстом.
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        const Positioned.fill(child: ColoredBox(color: _orange)),
        const Positioned(
          left: 19,
          top: 14,
          width: 98,
          height: 29,
          child: _DesignText(
            'Реклама',
            fontSize: 22,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const Positioned(
          left: 19,
          top: 44,
          width: 104,
          height: 32,
          child: _DesignText(
            'здесь могла быть\nваша реклама',
            fontSize: 12,
            weight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
        Positioned(
          left: 202,
          top: 7,
          width: 129,
          height: 129,
          child: Image.asset(
            'assets/images/speaker.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _buildSliderIndicator() {
    return Stack(
      children: [
        Positioned(
          left: 294,
          top: 288,
          width: 8,
          height: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _bannerPage == 0 ? _sliderOrange : _surface,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          left: 307,
          top: 288,
          width: 38,
          height: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _bannerPage == 1 ? _sliderOrange : _surface,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesHeader() {
    return Stack(
      children: [
        const Positioned(
          left: 24,
          top: 308,
          width: 96,
          height: 24,
          child: _DesignText(
            'Категории',
            fontSize: 18,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Positioned(
          left: 265,
          top: 315,
          width: 81,
          height: 13,
          child: GestureDetector(
            onTap: () => _showMessage('Все категории'),
            child: const _DesignText(
              'Посмотреть все',
              fontSize: 10,
              weight: FontWeight.w500,
              color: _orange,
              underline: true,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCategoryItems() {
    const categories = <_Category>[
      _Category(
        title: 'Одежда',
        circleLeft: 26,
        imageLeft: 34,
        imageTop: 354,
        textLeft: 35,
        textWidth: 43,
        image: 'assets/images/category_clothes.png',
      ),
      _Category(
        title: 'Недвижимость',
        circleLeft: 110,
        imageLeft: 118,
        imageTop: 350,
        textLeft: 103,
        textWidth: 75,
        image: 'assets/images/category_realestate.png',
      ),
      _Category(
        title: 'Электроника',
        circleLeft: 199,
        imageLeft: 206,
        imageTop: 354,
        textLeft: 195,
        textWidth: 67,
        image: 'assets/images/category_electronics.png',
      ),
      _Category(
        title: 'Все для дома',
        circleLeft: 284,
        imageLeft: 292,
        imageTop: 354,
        textLeft: 279,
        textWidth: 69,
        image: 'assets/images/category_home.png',
      ),
    ];

    final result = <Widget>[];
    for (final category in categories) {
      result.add(
        Positioned(
          left: category.circleLeft,
          top: 346,
          width: 60,
          height: 60,
          child: GestureDetector(
            onTap: () => _showMessage('Категория: ${category.title}'),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      );
      result.add(
        Positioned(
          left: category.imageLeft,
          top: category.imageTop,
          width: 44,
          height: 44,
          child: IgnorePointer(
            child: Image.asset(category.image, fit: BoxFit.contain),
          ),
        ),
      );
      result.add(
        Positioned(
          left: category.textLeft,
          top: 416,
          width: category.textWidth,
          height: 13,
          child: Text(
            category.title,
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: const TextStyle(
              fontFamily: 'Involve',
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 10,
              height: 1,
            ),
          ),
        ),
      );
    }
    return result;
  }

  Widget _buildRecommendationsHeader() {
    return const Positioned(
      left: 24,
      top: 448,
      width: 138,
      height: 24,
      child: _DesignText(
        'Рекомендации',
        fontSize: 18,
        weight: FontWeight.w700,
        color: Colors.white,
      ),
    );
  }

  List<Widget> _buildProductCards() {
    final products = _visibleProducts;
    if (products.isEmpty) {
      return const [
        Positioned(
          left: 24,
          top: 490,
          width: 320,
          height: 30,
          child: _DesignText(
            'Ничего не найдено',
            fontSize: 11,
            weight: FontWeight.w400,
            color: _mutedText,
          ),
        ),
      ];
    }

    final result = <Widget>[];
    for (var i = 0; i < products.length; i++) {
      final product = products[i];
      final column = i % 2;
      final row = i ~/ 2;
      final left = column == 0 ? 24.0 : 194.0;
      final top = 485.0 + row * 202.0;
      result.add(
        Positioned(
          left: left,
          top: top,
          width: 154,
          height: 192,
          child: _ProductCard(
            product: product,
            isFavorite: _favorites.contains(product.id),
            onFavorite: () {
              setState(() {
                if (!_favorites.add(product.id)) {
                  _favorites.remove(product.id);
                }
              });
            },
          ),
        ),
      );
    }
    return result;
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.isFavorite,
    required this.onFavorite,
  });

  final _Product product;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: 10,
            top: 9,
            width: 133,
            height: 93,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2.5),
              child: Image.asset(
                product.image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const ColoredBox(color: _background),
              ),
            ),
          ),
          Positioned(
            left: 116,
            top: 16,
            width: 20,
            height: 20,
            child: Material(
              color: _surface,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onFavorite,
                child: Center(
                  child: isFavorite
                      ? const Icon(
                          Icons.favorite,
                          color: Colors.white,
                          size: 11,
                        )
                      : const SizedBox(
                          width: 12,
                          height: 12,
                          child: Center(
                            child: SizedBox(
                              width: 9,
                              height: 8,
                              child: CustomPaint(
                                painter: _HeartOutlinePainter(),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 10,
            top: 112,
            width: 118,
            height: 12,
            child: _DesignText(
              product.title,
              fontSize: 10,
              weight: FontWeight.w600,
              color: Colors.white,
              lineHeight: 12,
            ),
          ),
          Positioned(
            left: 10,
            top: 131,
            width: product.priceWidth,
            height: 16,
            child: _DesignText(
              product.price,
              fontSize: 12,
              weight: FontWeight.w700,
              color: Colors.white,
              lineHeight: 14,
            ),
          ),
          Positioned(
            left: 70,
            top: 131,
            width: 44,
            height: 16,
            child: Center(
              child: _DesignText(
                'Договорная',
                fontSize: 7,
                weight: FontWeight.w400,
                color: const Color(0xFFE25532),
                lineHeight: 12,
              ),
            ),
          ),
          const Positioned(
            left: 10,
            top: 159,
            width: 32,
            height: 12,
            child: _DesignText(
              'Алматы',
              fontSize: 8,
              weight: FontWeight.w700,
              color: _orange,
              lineHeight: 12,
            ),
          ),
          const Positioned(
            left: 10,
            top: 171,
            width: 58,
            height: 12,
            child: _DesignText(
              'Сегодня, 15:30',
              fontSize: 8,
              weight: FontWeight.w500,
              color: Colors.white,
              lineHeight: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DesignText extends StatelessWidget {
  const _DesignText(
    this.text, {
    required this.fontSize,
    required this.weight,
    required this.color,
    this.lineHeight,
    this.underline = false,
  });

  final String text;
  final double fontSize;
  final FontWeight weight;
  final Color color;
  final double? lineHeight;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: text.contains('\n') ? 2 : 1,
      softWrap: text.contains('\n'),
      overflow: TextOverflow.clip,
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: false,
        applyHeightToLastDescent: false,
      ),
      style: TextStyle(
        fontFamily: 'Involve',
        color: color,
        fontSize: fontSize,
        fontWeight: weight,
        height: lineHeight == null ? 1.0 : lineHeight! / fontSize,
        decoration: underline ? TextDecoration.underline : TextDecoration.none,
        decorationColor: color,
      ),
    );
  }
}

class _HeartOutlinePainter extends CustomPainter {
  const _HeartOutlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 0.5;
    final left = inset;
    final right = size.width - inset;
    final top = inset;
    final bottom = size.height - inset;
    final center = size.width / 2;
    final path = Path()
      ..moveTo(center, bottom)
      ..cubicTo(
        size.width * 0.39,
        size.height * 0.79,
        left,
        size.height * 0.55,
        left,
        size.height * 0.32,
      )
      ..cubicTo(left, top, size.width * 0.43, top, center, size.height * 0.27)
      ..cubicTo(size.width * 0.57, top, right, top, right, size.height * 0.32)
      ..cubicTo(
        right,
        size.height * 0.55,
        size.width * 0.61,
        size.height * 0.79,
        center,
        bottom,
      );

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HeartOutlinePainter oldDelegate) => false;
}

class _Category {
  const _Category({
    required this.title,
    required this.circleLeft,
    required this.imageLeft,
    required this.imageTop,
    required this.textLeft,
    required this.textWidth,
    required this.image,
  });

  final String title;
  final double circleLeft;
  final double imageLeft;
  final double imageTop;
  final double textLeft;
  final double textWidth;
  final String image;
}

class _Product {
  const _Product({
    required this.id,
    required this.title,
    required this.price,
    required this.priceWidth,
    required this.dealLeft,
    required this.dealWidth,
    required this.image,
  });

  final String id;
  final String title;
  final String price;
  final double priceWidth;
  final double dealLeft;
  final double dealWidth;
  final String image;
}
