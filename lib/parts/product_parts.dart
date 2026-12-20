import 'package:flutter/material.dart';
import '../classes/products.dart';
import '../firebase/shomo_firebase.dart';
import '../style.dart';

// ╔══════════════════════════════════════════════╗
// ║  كروت المنتجات
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════╗
// ║   كارت المنتج + صورة المنتج                ║
// ╚══════════════════════════════════════════╝

// ┌──── صورة المنتج: من assets أو من رابط ────┐
class ProductImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  const ProductImage(this.path, {super.key, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final error = Container(
      color: ShomoColors.beige,
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, color: ShomoColors.taupe),
    );

    if (path.isEmpty) return error;
    if (path.startsWith('http')) {
      return Image.network(path, fit: fit, errorBuilder: (_, _, _) => error);
    }
    return Image.asset(path, fit: fit, errorBuilder: (_, _, _) => error);
  }
}

// ╔══════════════════════════════════════════╗
// ║   ProductGallery: صور المنتج تتقلب          ║
// ║   ◀ اسحبي يمين/يسار ▶   ● ○ ○  (النقاط)    ║
// ╚══════════════════════════════════════════╝
class ProductGallery extends StatefulWidget {
  final List<String> images;
  const ProductGallery(this.images, {super.key});

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  int _page = 0; // ← رقم الصورة الظاهرة

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    if (images.length <= 1) {
      return ProductImage(images.isEmpty ? '' : images.first);
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── الصور (PageView = سحب يمين ويسار) ──
        PageView.builder(
          itemCount: images.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (_, i) => ProductImage(images[i]),
        ),

        // ── النقاط تحت ──
        Positioned(
          left: 0,
          right: 0,
          bottom: 8,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < images.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 14 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _page
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── شكل الشبكة (٢ في كل صف) ──
const productGridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  mainAxisSpacing: 14,
  crossAxisSpacing: 12,
  childAspectRatio: 0.6,
);

// ┌──── زيادة للسلة (مشتركة: المتجر + الماتشا) ────┐
// الزائر (Guest) ما يقدرش يشري
void addToCart(BuildContext context, Product product) {
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();

  if (product.price <= 0) {
    messenger.showSnackBar(
      const SnackBar(content: Text('This product is coming soon')),
    );
    return;
  }
  if (!Session.currentUser.canBuy) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Please log in to buy')),
    );
    return;
  }
  Cart.instance.add(product);
  messenger.showSnackBar(
    SnackBar(content: Text('${product.name} added to cart')),
  );
}

// ┌──── شارة الخصم (-10%) فوق الصورة: كارت + مربع ────┐
class DiscountBadge extends StatelessWidget {
  final Product product;
  const DiscountBadge(this.product, {super.key});

  @override
  Widget build(BuildContext context) {
    if (!product.hasDiscount) return const SizedBox.shrink();
    return Positioned(
      top: 8,
      left: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: ShomoColors.walnut,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text('-${product.discountPercent}%',
            style: ShomoFonts.caps(
                size: 10, weight: FontWeight.w700, color: Colors.white)),
      ),
    );
  }
}

// ┌──── زر القلب ❤ (مشترك: كارت المتجر + تفاصيل المنتج) ────┐
class FavoriteButton extends StatelessWidget {
  final Product product;
  const FavoriteButton(this.product, {super.key});

  @override
  Widget build(BuildContext context) {
    final favs = Favorites.instance;
    return AnimatedBuilder(
      animation: favs,
      builder: (_, _) {
        final liked = favs.contains(product);
        final icon = Icon(
          liked ? Icons.favorite : Icons.favorite_border,
          size: 22,
          color: liked ? ShomoColors.olive : ShomoColors.walnut,
        );
        return IconButton(
          visualDensity: VisualDensity.compact,
          icon: icon,
          onPressed: () => showSnack(
            context,
            favs.toggle(product)
                ? '${product.name} added to favorites ❤'
                : '${product.name} removed from favorites',
          ),
        );
      },
    );
  }
}

// ┌──── الكارت ────┐
class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ShomoColors.walnut.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── الصورة + شارة الخصم ──
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ProductGallery(product.images),
                DiscountBadge(product),
              ],
            ),
          ),

          // ── الاسم والسعر ──
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.category.toUpperCase(),
                  style: ShomoFonts.caps(size: 8.5, color: ShomoColors.taupe),
                ),
                const SizedBox(height: 2),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ShomoFonts.serif(
                    size: 19,
                    italic: true,
                    color: ShomoColors.espresso,
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (product.hasDiscount)
                            Text(
                              Product.format(product.price),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black45,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          Text(
                            Product.format(product.finalPrice),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: ShomoColors.walnut,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FavoriteButton(product), // ← ❤ للمفضلة
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.add_shopping_cart,
                          color: ShomoColors.walnut),
                      onPressed: () => addToCart(context, product),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ╔══════════════════════════════════════╗
// ║   كارت مربع (Bestsellers):              ║
// ║   ┌────────┐                           ║
// ║   │ صورة   │                           ║
// ║   └────────┘                           ║
// ║   REED DIFFUSER                        ║
// ║   65 LYD                               ║
// ╚══════════════════════════════════════╝

class ProductTile extends StatelessWidget {
  final Product product;
  const ProductTile({super.key, required this.product});

  // ── السعر (0 = لسه ما تحطش) ──
  static String priceText(Product p) =>
      p.price <= 0 ? 'PRICE SOON' : Product.format(p.finalPrice);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openDetails(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── الصورة مربعة ──
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductGallery(product.images),
                  DiscountBadge(product),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // ── الاسم ──
          Text(
            product.name.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ShomoFonts.caps(
              size: 10.5,
              weight: FontWeight.w600,
              color: ShomoColors.espresso,
            ),
          ),
          const SizedBox(height: 4),

          // ── السعر ──
          Row(
            children: [
              if (product.hasDiscount && product.price > 0) ...[
                Text(
                  Product.format(product.price),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black38,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                priceText(product),
                style: ShomoFonts.serif(size: 17, color: ShomoColors.walnut),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ╔══════════ تفاصيل المنتج (نافذة من تحت) ══════════╗
  void openDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ShomoColors.cream,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheet) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: AspectRatio(
                aspectRatio: 1.3,
                child: ProductGallery(product.images),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              product.category.toUpperCase(),
              style: ShomoFonts.caps(size: 9.5, color: ShomoColors.taupe),
            ),
            const SizedBox(height: 4),
            Text(
              product.name,
              style: ShomoFonts.serif(
                size: 30,
                italic: true,
                color: ShomoColors.espresso,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              priceText(product),
              style: ShomoFonts.serif(size: 22, color: ShomoColors.walnut),
            ),
            if (product.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                product.description,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: ShomoColors.espresso.withValues(alpha: 0.8),
                ),
              ),
            ],
            const SizedBox(height: 22),

            // ── زر السلة + ❤ جنبه ──
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ShomoColors.walnut,
                        foregroundColor: ShomoColors.cream,
                        shape: const RoundedRectangleBorder(),
                      ),
                      onPressed: () {
                        Navigator.pop(sheet);
                        addToCart(context, product); // ← نفس دالة السلة
                      },
                      child: Text(
                        'ADD TO CART',
                        style:
                            ShomoFonts.caps(size: 12, color: ShomoColors.cream),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    border: Border.all(color: ShomoColors.walnut),
                  ),
                  child: FavoriteButton(product), // ← نفس زر القلب
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ╔══════════════════════════════════════════════╗
// ║   ShomoField: حقل كتابة واحد للمشروع كامل      ║
// ║   (المنتجات + الأقسام) بدل ما نكرروه           ║
// ║   required = لازم يتعبى · number = أرقام بس    ║
// ║   extraCheck = شرط زيادة (مثلا الخصم 0-90)     ║
// ╚══════════════════════════════════════════════╝

class ShomoField extends StatelessWidget {
  final TextEditingController controller;
  final String? label; // ← الكلمة فوق الخانة (جوا الإطار)
  final String? hint; // ← الكلمة الباهتة جوا الخانة
  final IconData? icon; // ← أيقونة صغيرة على اليسار
  final bool required;
  final bool number;
  final int lines;
  final bool rounded; // ← true = شكل كبسولة
  final String? Function(String text)? extraCheck;

  const ShomoField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.icon,
    this.required = false,
    this.number = false,
    this.lines = 1,
    this.rounded = false,
    this.extraCheck,
  });

  // ┌──── التحقق (Validation) ────┐
  String? _validate(String? v) {
    final text = (v ?? '').trim();
    if (required && text.isEmpty) return 'Required';
    if (number && text.isNotEmpty && double.tryParse(text) == null) {
      return 'Numbers only';
    }
    if (text.isNotEmpty && extraCheck != null) return extraCheck!(text);
    return null;
  }

  // ┌──── الشكل: شفاف على الكريمي + خط رفيع (زي الدخول) ────┐
  OutlineInputBorder _line(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(rounded ? 50 : 16),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: lines,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      validator: _validate,
      cursorColor: ShomoColors.olive,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon == null
            ? null
            : Icon(icon, size: 20, color: ShomoColors.taupe),
        labelStyle: const TextStyle(color: ShomoColors.taupe),
        floatingLabelStyle: const TextStyle(color: ShomoColors.olive),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.45),
        contentPadding: rounded
            ? const EdgeInsets.symmetric(vertical: 2, horizontal: 20)
            : const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        enabledBorder: _line(ShomoColors.taupe.withValues(alpha: 0.35)),
        focusedBorder: _line(ShomoColors.olive, 1.4),
        errorBorder: _line(Colors.redAccent.withValues(alpha: 0.6)),
        focusedErrorBorder: _line(Colors.redAccent, 1.4),
      ),
    );
  }
}
