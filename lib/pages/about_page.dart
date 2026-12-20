import 'package:flutter/material.dart';
import '../classes/products.dart';
import '../classes/store_items.dart';
import '../parts/product_parts.dart';
import '../parts/home_parts.dart';
import '../style.dart';

// ╔══════════════════════════════════════════════╗
// ║  صفحة About + صفحة الماتشا
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════╗
// ║   صفحة More About Us — كلام كبير وواضح      ║
// ║                                            ║
// ║   ١) ABOUT US الكبيرة + النجوم              ║
// ║   ٢) الجملة الصغيرة                         ║
// ║   ٣) البنات في قوس كبير (روسهم طالعة)        ║
// ║   ٤) قصتنا (3 فقرات)                        ║
// ║   ٥) قيمنا 01 · 02 · 03                     ║
// ║   ٦) الخاتمة + الزر                         ║
// ╚══════════════════════════════════════════╝

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    // ── أحجام الكلام ──
    final body = TextStyle(
      fontSize: 16,
      height: 1.7,
      color: ShomoColors.espresso.withValues(alpha: 0.88),
    );

    return Scaffold(
      backgroundColor: ShomoColors.paper,
      appBar: AppBar(
        backgroundColor: ShomoColors.paper,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ShomoColors.walnut,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'SHOMO  GLOW',
          style: ShomoFonts.serif(
            size: 20,
            letterSpacing: 3,
            color: ShomoColors.walnut,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 40),
        children: [
          // ┌──── ١) ABOUT US ────┐
          _BigTitle(size: w * 0.24),
          const SizedBox(height: 18),

          // ┌──── ٢) الجملة الصغيرة (بخط مائل + خط جنبها) ────┐
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: ShomoColors.taupe, width: 2),
              ),
            ),
            child: Text(
              AboutText.intro,
              style: ShomoFonts.serif(
                size: 22,
                italic: true,
                height: 1.35,
                color: ShomoColors.espresso,
              ),
            ),
          ),
          const SizedBox(height: 34),

          // ┌──── ٣) البنات في القوس ────┐
          ArchImage(
            image: AboutText.aboutCutout,
            height: w * 0.95,
            archRatio: 0.84,
            wide: true,
          ),
          const SizedBox(height: 34),

          // ┌──── ٤) قصتنا ────┐
          Text(
            'OUR STORY',
            style: ShomoFonts.caps(
              size: 11,
              weight: FontWeight.w700,
              color: ShomoColors.taupe,
            ),
          ),
          const SizedBox(height: 12),
          for (final p in AboutText.story) ...[
            Text(p, style: body),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 16),

          // ┌──── ٥) قيمنا ────┐
          for (var i = 0; i < AboutText.values.length; i++)
            _ValueRow(
              number: i + 1,
              title: AboutText.values[i].$1,
              text: AboutText.values[i].$2,
            ),
          const SizedBox(height: 36),

          // ┌──── ٦) الخاتمة + الزر ────┐
          Center(
            child: Text(
              'More than light.',
              style: ShomoFonts.script(size: 46, color: ShomoColors.walnut),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: WoodPillButton(
              text: 'BACK TO SHOP',
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

// ╔══════════ ABOUT / US + النجوم ══════════╗
class _BigTitle extends StatelessWidget {
  final double size;
  const _BigTitle({required this.size});

  @override
  Widget build(BuildContext context) {
    final letters = ShomoFonts.serif(
      size: size,
      weight: FontWeight.w600,
      height: 0.86,
      letterSpacing: 2,
      color: ShomoColors.ghost,
    );
    final line = size * 0.86;

    return SizedBox(
      height: line * 2 + 4,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ABOUT', style: letters),
              Text('US', style: letters),
            ],
          ),
          Positioned(
            left: size * 0.95,
            top: size * 0.22,
            child: _Star(size * 0.2),
          ),
          Positioned(
            left: size * 0.42,
            top: line + size * 0.26,
            child: _Star(size * 0.17),
          ),
        ],
      ),
    );
  }
}

// ╔══════════ سطر قيمة (01  Hand-poured …) ══════════╗
class _ValueRow extends StatelessWidget {
  final int number;
  final String title;
  final String text;

  const _ValueRow({
    required this.number,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: ShomoColors.walnut.withValues(alpha: 0.15)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Text(
              number.toString().padLeft(2, '0'),
              style: ShomoFonts.serif(size: 28, color: ShomoColors.taupe),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ShomoFonts.serif(
                    size: 24,
                    italic: true,
                    color: ShomoColors.espresso,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: ShomoColors.espresso.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── نجمة ✦ ──
class _Star extends StatelessWidget {
  final double size;
  const _Star(this.size);

  @override
  Widget build(BuildContext context) => Text(
        '✦',
        style: TextStyle(fontSize: size, color: ShomoColors.taupe, height: 1),
      );
}

// ╔══════════════════════════════════════════╗
// ║   قسم الماتشا (لما تضغط على شريحة الماتشا)  ║
// ║                                            ║
// ║   ١) العنوان + السعر + الكلام               ║
// ║   ٢) الصورة الكبيرة + الوردة                ║
// ║   ٣) كروت الماتشا (بلا أسعار)               ║
// ║   ٤) الكارت الكبير (صورة ٨٢)               ║
// ╚══════════════════════════════════════════╝

class MatchaPage extends StatelessWidget {
  const MatchaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = MatchaList.matcha;

    return Scaffold(
      backgroundColor: ShomoColors.cream,
      body: CustomScrollView(
        slivers: [
          // ┌──────── الهيدر ────────┐
          SliverAppBar(
            pinned: true,
            backgroundColor: ShomoColors.cream,
            surfaceTintColor: Colors.transparent,
            foregroundColor: ShomoColors.olive,
            centerTitle: true,
            title: Text(
              c.name,
              style: ShomoFonts.serif(
                size: 22,
                letterSpacing: 5,
                color: ShomoColors.olive,
              ),
            ),
          ),

          // ┌──────── ١) العنوان + السعر + الكلام ────────┐
          SliverToBoxAdapter(child: _Intro(collection: c)),

          // ┌──────── ٢) الصورة الكبيرة + الوردة ────────┐
          SliverToBoxAdapter(
            child: MatchaBand(
              backgroundImage: c.heroImage,
              featureImage: c.flowerImage,
              subtitle: 'Hand-poured Matcha Candle',
              title: 'Collection',
            ),
          ),

          // ┌──────── ٣) عنوان الكروت ────────┐
          SliverToBoxAdapter(
            child: _SectionTitle(
              kicker: 'SHOP THE COLLECTION',
              title: 'Every Shade of Green',
            ),
          ),

          // ┌──────── كروت الماتشا (٢ في كل صف) ────────┐
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 22,
                crossAxisSpacing: 14,
                childAspectRatio: 0.58,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) => GestureDetector(
                  // ← ضغطة: الصورة تتكبر (وتقدري تسحبي للباقيين)
                  onTap: () => _openPhotos(context, c, i),
                  child: _ItemCard(item: c.items[i]),
                ),
                childCount: c.items.length,
              ),
            ),
          ),

          // ┌──────── ٤) الكارت الكبير (صورة ٨٢) ────────┐
          if (c.signature != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
                child: _SignatureCard(item: c.signature!),
              ),
            ),

          // ┌──────── الخاتمة ────────┐
          const SliverToBoxAdapter(child: _Footer()),
        ],
      ),
    );
  }
}

// ┌──── فتح صور الماتشا: تتكبر شوية (زي About Us) ────┐
void _openPhotos(BuildContext context, Collection c, int start) {
  showDialog(
    context: context,
    barrierColor: ShomoColors.oliveDark.withValues(alpha: 0.6),
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(22),
      child: _PhotoViewer(
        images: [for (final it in c.items) it.image],
        start: start,
      ),
    ),
  );
}

// ╔══════════ عارض الصور (مربع كبير وسط الشاشة) ══════════╗
// ║  اسحبي يمين/يسار · قرّبي بصبعين · ضغطة برا = يسكّر     ║
// ╚═══════════════════════════════════════════════════════╝
class _PhotoViewer extends StatefulWidget {
  final List<String> images;
  final int start;
  const _PhotoViewer({required this.images, required this.start});

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _ctrl = PageController(initialPage: widget.start);
  late int _page = widget.start;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: 0.8,
            child: PageView.builder(
              controller: _ctrl,
              itemCount: widget.images.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => InteractiveViewer(
                maxScale: 3,
                child: Image.asset(widget.images[i], fit: BoxFit.cover),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // ── النقاط ──
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.images.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 16 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == _page
                      ? ShomoColors.cream
                      : ShomoColors.cream.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ╔══════════ ١) العنوان + السعر + الكلام ══════════╗
class _Intro extends StatelessWidget {
  final Collection collection;
  const _Intro({required this.collection});

  @override
  Widget build(BuildContext context) {
    final c = collection;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.kicker, style: ShomoFonts.caps(color: ShomoColors.sage)),
          const SizedBox(height: 10),
          Text(
            c.headline,
            style: ShomoFonts.serif(
              size: 50,
              italic: true,
              height: 1.0,
              color: ShomoColors.espresso,
            ),
          ),
          const SizedBox(height: 18),

          // ── السعر ──
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: ShomoColors.sage,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  c.priceLabel,
                  style: ShomoFonts.caps(
                    size: 12,
                    color: ShomoColors.cream,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'HAND-POURED · SMALL BATCH',
                  style: ShomoFonts.caps(
                    size: 9.5,
                    color: ShomoColors.espresso.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── زر السلة (منتج واحد: Matcha Candle) ──
          if (c.signature != null)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ShomoColors.sage,
                  foregroundColor: ShomoColors.cream,
                  shape: const StadiumBorder(),
                ),
                onPressed: () => addToCart(context, c.signature!.toProduct()),
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 19),
                label: const Text('Add to cart'),
              ),
            ),
          const SizedBox(height: 18),

          // ── الكلام على شمع الماتشا ──
          Text(
            c.description,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.65,
              color: ShomoColors.espresso.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 22),

          // ── المميزات ──
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(
                  color: ShomoColors.espresso.withValues(alpha: 0.15),
                ),
              ),
            ),
            child: Row(
              children: [
                for (var i = 0; i < c.features.length; i++)
                  Expanded(
                    child: _Feature(
                      icon: _featureIcons[i % _featureIcons.length],
                      label: c.features[i],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _featureIcons = [
    Icons.eco_outlined,
    Icons.local_fire_department_outlined,
    Icons.spa_outlined,
  ];
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Feature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: ShomoColors.sage, size: 22),
        const SizedBox(height: 6),
        Text(
          label.toUpperCase(),
          textAlign: TextAlign.center,
          style: ShomoFonts.caps(size: 9, color: ShomoColors.espresso),
        ),
      ],
    );
  }
}

// ╔══════════ عنوان قسم ══════════╗
class _SectionTitle extends StatelessWidget {
  final String kicker;
  final String title;
  const _SectionTitle({required this.kicker, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 36, 22, 20),
      child: Column(
        children: [
          Text(kicker, style: ShomoFonts.caps(color: ShomoColors.sage)),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: ShomoFonts.serif(
              size: 32,
              italic: true,
              color: ShomoColors.espresso,
            ),
          ),
          const SizedBox(height: 12),
          Container(width: 40, height: 1, color: ShomoColors.sage),
        ],
      ),
    );
  }
}

// ╔══════════ كارت ماتشا (بلا سعر) ══════════╗
class _ItemCard extends StatelessWidget {
  final CollectionItem item;
  const _ItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: double.infinity,
              child: Image.asset(item.image, fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(item.tag, style: ShomoFonts.caps(size: 9, color: ShomoColors.sage)),
        const SizedBox(height: 2),
        Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ShomoFonts.serif(
            size: 21,
            italic: true,
            color: ShomoColors.espresso,
          ),
        ),
      ],
    );
  }
}

// ╔══════════ الكارت الكبير (صورة ٨٢) ══════════╗
class _SignatureCard extends StatelessWidget {
  final CollectionItem item;
  const _SignatureCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(item.image, fit: BoxFit.cover),
            // ── تدرج زيتوني لوطا ──
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    ShomoColors.oliveDark.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.tag,
                    style: ShomoFonts.caps(color: ShomoColors.sageLight),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.name,
                    style: ShomoFonts.script(size: 46, color: ShomoColors.cream),
                  ),
                  const SizedBox(height: 10),
                  // ── السعر + زر السلة ──
                  Row(
                    children: [
                      Text(
                        Product.format(item.price),
                        style: ShomoFonts.serif(
                            size: 22, color: ShomoColors.cream),
                      ),
                      const Spacer(),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ShomoColors.cream,
                          side: const BorderSide(color: ShomoColors.cream),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () =>
                            addToCart(context, item.toProduct()),
                        icon: const Icon(Icons.add_shopping_cart_rounded,
                            size: 18),
                        label: const Text('Add to cart'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ╔══════════ الخاتمة ══════════╗
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 40, 22, 50),
      child: Column(
        children: [
          Text(
            'Slow down, light up.',
            style: ShomoFonts.script(size: 38, color: ShomoColors.olive),
          ),
          const SizedBox(height: 10),
          Text(
            'SHOMO  &  GLOW',
            style: ShomoFonts.caps(color: ShomoColors.espresso.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}
