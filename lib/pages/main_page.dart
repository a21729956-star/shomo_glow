import 'package:flutter/material.dart';
import '../classes/products.dart';
import '../classes/store_items.dart';
import '../firebase/shomo_firebase.dart';
import '../parts/home_parts.dart';
import '../parts/product_parts.dart';
import '../style.dart';
import 'admin_page.dart';
import 'category_page.dart';
import 'checkout_page.dart';

// ╔══════════════════════════════════════════════╗
// ║  الشريط تحت + الرئيسية + المتجر
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════╗
// ║   الهيكل الرئيسي: الهيدر فوق + الشريط لوطا   ║
// ╚══════════════════════════════════════════╝

class ShomoFrame extends StatefulWidget {
  const ShomoFrame({super.key});

  @override
  State<ShomoFrame> createState() => _ShomoFrameState();
}

// ┌──── التبويب الحالي (0 Home · 1 Shop · 2 Favorites · 3 Cart · 4 Account) ────┐
final ValueNotifier<int> shomoTab = ValueNotifier<int>(0);

class _ShomoFrameState extends State<ShomoFrame> {
  int get _tab => shomoTab.value;

  // ── التبويب يتبدل من أي مكان (مثلا زر Shop Now) ──
  void _goTo(int tab) => shomoTab.value = tab;
  void _refresh() => setState(() {});

  @override
  void initState() {
    super.initState();
    shomoTab.addListener(_refresh);
  }

  @override
  void dispose() {
    shomoTab.removeListener(_refresh);
    super.dispose();
  }

  // ┌──────────── تسجيل الخروج ────────────┐
  Future<void> _logout() async {
    await ShomoAuth().logout(); // ← FirebaseAuth.instance.signOut()
    shomoTab.value = 0; // ← المرة الجاية يبدا من Home
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil("login", (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ┌──────────── الهيدر فوق ────────────┐
      appBar: AppBar(
        backgroundColor: ShomoColors.cream,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 66,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleIconButton(
            onTap: () {},
            child: const Icon(Icons.menu, color: Colors.black87),
          ),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_fire_department_outlined,
                color: ShomoColors.olive, size: 20),
            Text(
              'SHOMO  &  GLOW',
              style: ShomoFonts.serif(
                size: 20,
                letterSpacing: 2,
                color: ShomoColors.olive,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleIconButton(
              onTap: () => _goTo(3),
              child: const CartBadgeIcon(),
            ),
          ),
        ],
      ),

      // ┌──────────── المحتوى ────────────┐
      body: IndexedStack(
        index: _tab,
        children: [
          const HomeTab(),
          const ShopTab(),
          const _FavoritesPage(),
          const _CartPage(),
          _AccountPage(onLogout: _logout),
        ],
      ),

      // ┌──────────── زر تواصل معنا ────────────┐
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              backgroundColor: ShomoColors.olive,
              foregroundColor: ShomoColors.cream,
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Contact us'),
              onPressed: () => showContactSheet(context), // ← نافذة التواصل
            )
          : null,

      // ┌──────────── الشريط لوطا ────────────┐
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: _goTo,
        type: BottomNavigationBarType.fixed,
        backgroundColor: ShomoColors.cream,
        selectedItemColor: ShomoColors.olive,
        unselectedItemColor: Colors.black54,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined), label: 'Shop'),
          BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border), label: 'Favorites'),
          BottomNavigationBarItem(icon: CartBadgeIcon(), label: 'Cart'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Account'),
        ],
      ),
    );
  }
}

// ╔══════════ زر دايري (☰ والسلة فوق) ══════════╗
class CircleIconButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const CircleIconButton({super.key, required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black12),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ╔══════════ أيقونة السلة + الرقم (تتحدث وحدها) ══════════╗
class CartBadgeIcon extends StatelessWidget {
  const CartBadgeIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Cart.instance,
      builder: (_, _) => Badge(
        label: Text('${Cart.instance.count}'),
        backgroundColor: ShomoColors.olive,
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}

// ╔══════════ صفحة المفضلة ❤ ══════════╗
// ║  نفس كارت المتجر (ProductCard)         ║
// ║  وتتحدث وحدها من Favorites.instance    ║
// ╚═══════════════════════════════════════╝
class _FavoritesPage extends StatelessWidget {
  const _FavoritesPage();

  @override
  Widget build(BuildContext context) {
    final favs = Favorites.instance;
    return AnimatedBuilder(
      animation: favs,
      builder: (_, _) => favs.isEmpty
          ? const _Message(
              icon: Icons.favorite_border,
              text: 'No favorites yet\nTap ❤ on any product',
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
              itemCount: favs.count,
              gridDelegate: productGridDelegate,
              itemBuilder: (_, i) => ProductCard(product: favs.items[i]),
            ),
    );
  }
}

// ╔══════════ صفحة السلة ══════════╗
class _CartPage extends StatelessWidget {
  const _CartPage();

  // ┌──── الشراء: الزائر لازم يدخل أول (السلة تقعد كيف هي) ────┐
  void _checkout(BuildContext context) {
    if (Session.currentUser.canBuy) {
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const CheckoutPage()));
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('Log in to complete your order'),
        action: SnackBarAction(
          label: 'Log in',
          onPressed: () => Navigator.of(context).pushNamed("login"),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final cart = Cart.instance;

    return AnimatedBuilder(
      animation: cart,
      builder: (_, _) {
        if (cart.isEmpty) {
          return const _Message(
            icon: Icons.shopping_cart_outlined,
            text: 'Your cart is empty',
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: cart.items.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, i) {
                  final p = cart.items[i];
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(p.image,
                          width: 52, height: 52, fit: BoxFit.cover),
                    ),
                    title: Text(p.name),
                    subtitle: Text(Product.format(p.finalPrice)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => cart.remove(p),
                    ),
                  );
                },
              ),
            ),
            // ┌──── المكافأة + المجموع ────┐
            Container(
              padding: const EdgeInsets.all(16),
              color: ShomoColors.cream,
              child: Column(
                children: [
                  _RewardBox(cart),
                  const SizedBox(height: 10),
                  _line('Subtotal', cart.subtotal),
                  if (cart.discount > 0) _line('Discount 10%', -cart.discount),
                  if (cart.hasGift)
                    _line('Gift: ${cart.gift}', 0, note: 'FREE'),
                  const Divider(),
                  _line('Total', cart.total, bold: true),
                  const SizedBox(height: 10),
                  // ── إتمام الشراء: بيانات الزبون + تأكيد ──
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: ShomoColors.walnut,
                          shape: const StadiumBorder()),
                      onPressed: () => _checkout(context),
                      child: const Text('Checkout'),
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

  // ── سطر: اسم ← مبلغ ──
  Widget _line(String label, double value, {bool bold = false, String? note}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: bold ? 16 : 13,
      color: bold ? ShomoColors.olive : ShomoColors.espresso,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(note ?? Product.format(value), style: style),
        ],
      ),
    );
  }
}

// ╔══════════ صندوق المكافأة (100 د.ل) ══════════╗
// ║  قبل: كم باقي + شريط تقدّم                    ║
// ║  بعد: تختار خصم 10% ولا هدية                  ║
// ╚═══════════════════════════════════════════╝
class _RewardBox extends StatelessWidget {
  final Cart cart;
  const _RewardBox(this.cart);

  @override
  Widget build(BuildContext context) {
    // ── لسّه ما وصلش ──
    if (!cart.unlocked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add ${Product.format(cart.remaining)} more to get 10% off or a free gift 🎁',
            style: const TextStyle(fontSize: 12.5, color: ShomoColors.espresso),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: cart.subtotal / Cart.rewardAt,
            minHeight: 5,
            borderRadius: BorderRadius.circular(4),
            color: ShomoColors.olive,
            backgroundColor: ShomoColors.beige,
          ),
        ],
      );
    }

    // ── وصل 100: يختار ──
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('🎉 You unlocked a reward — choose one:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, children: [
          _chip('10% off', cart.reward == CartReward.discount,
              () => cart.choose(CartReward.discount)),
          _chip('Free gift 🎁', cart.reward == CartReward.gift,
              () => cart.choose(CartReward.gift)),
        ]),
        if (cart.reward == CartReward.gift)
          Wrap(spacing: 8, children: [
            for (final g in Cart.gifts)
              _chip(g, cart.gift == g, () => cart.chooseGift(g)),
          ]),
      ],
    );
  }

  Widget _chip(String label, bool on, VoidCallback tap) => ChoiceChip(
        label: Text(label),
        selected: on,
        showCheckmark: false,
        selectedColor: ShomoColors.olive,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
            fontSize: 12, color: on ? ShomoColors.cream : ShomoColors.espresso),
        shape: const StadiumBorder(),
        onSelected: (_) => tap(),
      );
}

// ╔══════════ صفحة الحساب ══════════╗
class _AccountPage extends StatelessWidget {
  final VoidCallback onLogout;
  const _AccountPage({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final user = Session.currentUser;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: ShomoColors.beige,
            child: Icon(Icons.person, size: 44, color: ShomoColors.olive),
          ),
          const SizedBox(height: 12),
          if (user.name.isNotEmpty)
            Text(user.name,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w600)),
          Text('Logged in as ${user.displayRole}',
              style: const TextStyle(fontSize: 16)),
          if (user.canBuy) ...[
            const SizedBox(height: 4),
            Text(user.email, style: const TextStyle(color: Colors.black54)),
          ],
          // ── زر لوحة الأدمن (للأدمن بس) ──
          if (user.canManageProducts) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: ShomoColors.walnut,
                foregroundColor: ShomoColors.cream,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text('Manage products'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const ManageProductsPage()),
              ),
            ),
            const SizedBox(height: 10),
            // ── زر الأدمن: زيادة قسم في Firestore ──
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: ShomoColors.olive,
                foregroundColor: ShomoColors.cream,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Categories'),
              onPressed: () => Navigator.of(context).pushNamed("addcategory"),
            ),
          ],
          // ── طلبياتي (للزبون/الأدمن اللي داخل بحساب) ──
          if (user.canBuy) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(user.canManageProducts ? 'All orders' : 'My orders'),
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyOrdersPage())),
            ),
          ],
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: onLogout,
            child: Text(user.canBuy ? 'Logout' : 'Login'),
          ),
        ],
      ),
    );
  }
}

// ╔══════════════════════════════════════════╗
// ║   الصفحة الرئيسية: الشريط المتحرك           ║
// ║   (باقي الأقسام نزيدوهم بعدين)              ║
// ╚══════════════════════════════════════════╝

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _pageCtrl = PageController();
  int _page = 0;

  final List<BannerSlide> _slides = BannerList.homeSlides;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  // ┌──── فتح صفحة الشريحة ────┐
  void _openSlide(BannerSlide s) {
    // ── زر يودّي لتبويب (Shop Now ← Shop) ──
    if (s.tab != null) {
      shomoTab.value = s.tab!;
      return;
    }
    if (!s.hasPage) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Coming soon')));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: s.page!));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
      children: [
        // ┌──────── الشريط المتحرك (يمين / يسار) ────────┐
        SizedBox(
          height: 370,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: PhoneBanner(
                slide: _slides[i],
                onTap: () => _openSlide(_slides[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ┌──────── النقاط تحت الشريط ────────┐
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slides.length, (i) {
            final active = i == _page;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: active ? ShomoColors.olive : Colors.black26,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
        const SizedBox(height: 28),

        // ┌──────── قسم About (الفوّاحة · ABOUT US · الكبريت) ────────┐
        const AboutSection(),
        const SizedBox(height: 36),

        // ┌──────── Shop by category ────────┐
        const CategoryOvals(),

        // ┌──────── عرض مميز جاي قريبا (فيديو) ────────┐
        const ComingSoonVideo(),
        const DeliveryVideo(), // ← وصول طلبيتك (فيديو يمين)

        // ┌──────── آراء الزبائن (Firestore) ────────┐
        const ReviewsSection(),

        // ┌──────── رحلة الطلبية (أيقونات بخط) ────────┐
        const OrderJourney(),
        const SizedBox(height: 70), // ← مساحة تحت باش زر Contact us العايم ما يغطيش الآراء
      ],
    );
  }
}

// ╔══════════════════════════════════════════╗
// ║   المتجر — المنتجات من Firestore مباشرة     ║
// ║   (الأدمن يزيد منتج ← يبان هني في نفس اللحظة) ║
// ╚══════════════════════════════════════════╝

class ShopTab extends StatelessWidget {
  const ShopTab({super.key});

  @override
  Widget build(BuildContext context) =>
      const ProductBrowser(banner: ShomoImages.shopBanner);
}

// ╔══════════════════════════════════════════════╗
// ║   صفحة منتجات كاملة (من البنرات)               ║
// ║   Shop Now ← كل المنتجات                       ║
// ║   Black Friday ← التخفيضات بس (saleOnly)       ║
// ╚══════════════════════════════════════════════╝

class ProductListPage extends StatelessWidget {
  final String title;
  final bool saleOnly;
  const ProductListPage({super.key, required this.title, this.saleOnly = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShomoColors.cream,
      appBar: AppBar(
        backgroundColor:
            saleOnly ? ShomoColors.oliveDark : ShomoColors.cream,
        foregroundColor: saleOnly ? Colors.white : ShomoColors.walnut,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          title,
          style: ShomoFonts.serif(
            size: 20,
            letterSpacing: 4,
            color: saleOnly ? Colors.white : ShomoColors.walnut,
          ),
        ),
      ),
      body: ProductBrowser(saleOnly: saleOnly),
    );
  }
}

// ╔══════════════════════════════════════════════╗
// ║   ProductBrowser: المنتجات + فلترة + ترتيب      ║
// ║   [ All ][ Candles ][ Diffusers ]...   ⇅ Sort  ║
// ║   ┌────┐ ┌────┐                                ║
// ║   │    │ │    │   (من Firestore مباشرة)         ║
// ╚══════════════════════════════════════════════╝

enum ProductSort { featured, priceLow, priceHigh, name }

class ProductBrowser extends StatefulWidget {
  final bool saleOnly; // ← true = التخفيضات بس
  final String? banner; // ← صورة فوق (نفس بانر صفحة القسم)
  const ProductBrowser({super.key, this.saleOnly = false, this.banner});

  @override
  State<ProductBrowser> createState() => _ProductBrowserState();
}

class _ProductBrowserState extends State<ProductBrowser> {
  final _stream = ProductStore().watchAll();
  String _category = 'All'; // ← القسم المختار
  ProductSort _sort = ProductSort.featured; // ← الترتيب

  static const _sortNames = {
    ProductSort.featured: 'Featured',
    ProductSort.priceLow: 'Price: Low → High',
    ProductSort.priceHigh: 'Price: High → Low',
    ProductSort.name: 'Name: A → Z',
  };

  // ┌──── فلترة + ترتيب ────┐
  List<Product> _apply(List<Product> all) {
    final list = [
      for (final p in all)
        if ((!widget.saleOnly || p.hasDiscount) &&
            (_category == 'All' || p.category == _category))
          p,
    ];
    switch (_sort) {
      case ProductSort.priceLow:
        list.sort((a, b) => a.finalPrice.compareTo(b.finalPrice));
      case ProductSort.priceHigh:
        list.sort((a, b) => b.finalPrice.compareTo(a.finalPrice));
      case ProductSort.name:
        list.sort((a, b) => a.name.compareTo(b.name));
      case ProductSort.featured:
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Product>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: ShomoColors.walnut),
          );
        }
        if (snap.hasError) {
          return _Message(
            icon: Icons.wifi_off,
            text: 'Could not load products\n${snap.error}',
          );
        }

        final all = snap.data ?? [];
        // ── الأقسام: الأربعة + أي قسم عنده منتجات ──
        final categories = <String>{
          ...CategoryList.names,
          for (final p in all) p.category,
        }.toList();
        final products = _apply(all);

        // ── كل شي يتسكرل مع بعض: البانر ← الأقسام ← المنتجات ──
        return CustomScrollView(
          slivers: [
            // ┌──── البانر (نفس WaveBanner متع صفحة القسم) ────┐
            if (widget.banner != null)
              SliverToBoxAdapter(
                child: WaveBanner(title: 'Shop', image: widget.banner!),
              ),

            // ┌──── شريط الأقسام ────┐
            SliverToBoxAdapter(
              child: SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                children: [
                  for (final c in ['All', ...categories])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: _category == c,
                        showCheckmark: false,
                        selectedColor: ShomoColors.walnut,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: _category == c
                              ? ShomoColors.cream
                              : ShomoColors.espresso,
                        ),
                        shape: const StadiumBorder(),
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    ),
                ],
              ),
            ),
            ),

            // ┌──── العدد + الترتيب ────┐
            SliverToBoxAdapter(
              child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 6, 0),
              child: Row(
                children: [
                  Text(
                    '${products.length} ITEMS',
                    style: ShomoFonts.caps(size: 10, color: ShomoColors.taupe),
                  ),
                  const Spacer(),
                  PopupMenuButton<ProductSort>(
                    initialValue: _sort,
                    color: ShomoColors.cream,
                    onSelected: (s) => setState(() => _sort = s),
                    itemBuilder: (_) => [
                      for (final e in _sortNames.entries)
                        PopupMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          const Icon(Icons.swap_vert,
                              size: 18, color: ShomoColors.walnut),
                          const SizedBox(width: 4),
                          Text(
                            _sortNames[_sort]!,
                            style: const TextStyle(
                                fontSize: 12, color: ShomoColors.walnut),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),

            // ┌──── المنتجات ────┐
            if (products.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _Message(
                  icon: widget.saleOnly
                      ? Icons.local_offer_outlined
                      : Icons.storefront_outlined,
                  text: widget.saleOnly
                      ? 'No offers right now'
                      : 'No products here yet',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 90),
                sliver: SliverGrid.builder(
                  itemCount: products.length,
                  gridDelegate: productGridDelegate,
                  itemBuilder: (_, i) => ProductCard(product: products[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ╔══════════ رسالة في النص (سلة فاضية، ما فيش منتجات...) ══════════╗
class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Message({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: ShomoColors.taupe),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: ShomoFonts.serif(size: 22, color: ShomoColors.espresso),
            ),
          ],
        ),
      ),
    );
  }
}
