import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../classes/products.dart';
import '../classes/store_items.dart';
import '../firebase/shomo_firebase.dart';
import '../parts/product_parts.dart';
import '../style.dart';

// ╔══════════════════════════════════════════════╗
// ║  الأدمن: المنتجات + تعديل منتج + إضافة قسم
// ╚══════════════════════════════════════════════╝

// ╔══════════════════════════════════════════╗
// ║   لوحة الأدمن: المنتجات                      ║
// ║   ➕ زيادة · ✏️ تعديل · 🗑 مسح                 ║
// ╚══════════════════════════════════════════╝

class ManageProductsPage extends StatelessWidget {
  const ManageProductsPage({super.key});

  // ┌──── تأكيد قبل المسح ────┐
  Future<void> _confirmDelete(BuildContext context, Product p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('"${p.name}" will be removed from the shop.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) await ProductStore().delete(p.id);
  }

  // ┌──── زيادة المنتجات الجاهزة لـ Firebase (بضغطة وحدة) ────┐
  Future<void> _addStarters(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add starter products?'),
        content: Text(
          '${ReadyProducts.all.length} products (candles, diffusers, oils, '
          'matches) will be added with price 0.\nEdit each one to set its price.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final service = ProductStore();
    for (final p in ReadyProducts.all) {
      await service.add(p);
    }
    if (context.mounted) {
      showSnack(context, 'Starter products added');
    }
  }

  void _openForm(BuildContext context, [Product? product]) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductEditorPage(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShomoColors.cream,
      appBar: AppBar(
        backgroundColor: ShomoColors.cream,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ShomoColors.walnut,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Add starter products',
            icon: const Icon(Icons.playlist_add),
            onPressed: () => _addStarters(context),
          ),
        ],
        title: Text(
          'ADMIN · PRODUCTS',
          style: ShomoFonts.serif(size: 20, letterSpacing: 2, color: ShomoColors.walnut),
        ),
      ),

      // ┌──── زر الزيادة ────┐
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: ShomoColors.walnut,
        foregroundColor: ShomoColors.cream,
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
        onPressed: () => _openForm(context),
      ),

      // ┌──── القائمة (تتحدث وحدها) ────┐
      body: StreamBuilder<List<Product>>(
        stream: ProductStore().watchAll(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final products = snap.data ?? [];
          if (products.isEmpty) {
            return Center(
              child: Text(
                'No products yet.\nTap "Add product" to start.',
                textAlign: TextAlign.center,
                style: ShomoFonts.serif(size: 22, color: ShomoColors.espresso),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final p = products[i];
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: ProductImage(p.image),
                    ),
                  ),
                  title: Text(p.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    p.hasDiscount
                        ? '${Product.format(p.finalPrice)}  (-${p.discountPercent}%)'
                        : Product.format(p.price),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _openForm(context, p),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: () => _confirmDelete(context, p),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ╔══════════════════════════════════════════╗
// ║   فورم المنتج (زيادة أو تعديل)               ║
// ║   الاسم · السعر · الخصم · القسم · الوصف · الصورة ║
// ╚══════════════════════════════════════════╝

class ProductEditorPage extends StatefulWidget {
  final Product? product; // ← null = منتج جديد
  const ProductEditorPage({super.key, this.product});

  @override
  State<ProductEditorPage> createState() => _ProductEditorPageState();
}

class _ProductEditorPageState extends State<ProductEditorPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _price = TextEditingController(
      text: widget.product?.price.toStringAsFixed(0));
  late final _discount = TextEditingController(
      text: '${widget.product?.discountPercent ?? 0}');
  // ── الترتيب في المتجر (1 = أول واحد) ──
  late final _order =
      TextEditingController(text: '${widget.product?.order ?? 99}');
  // ── القسم: لازم يكون واحد من الأقسام الأربعة ──
  late String _category =
      CategoryList.names.contains(widget.product?.category)
          ? widget.product!.category
          : CategoryList.names.first;
  late final _description =
      TextEditingController(text: widget.product?.description);
  // ── صور المنتج (أكثر من صورة) ──
  late List<String> _images = [...?widget.product?.images];
  // ── نفس الصور بالأرقام (كتابة): مثلا 6, 5, 7 ──
  late final _imageNumbers = TextEditingController(text: _numbersText);
  bool _saving = false;

  // ── الصور ← نص بالأرقام (6, 5, 7) ──
  String get _numbersText =>
      _images.map(ShomoImages.numberOf).where((n) => n.isNotEmpty).join(', ');

  // ┌──── الكتابة (6, 5, 7) ← قائمة صور ────┐
  void _readNumbers(String text) {
    setState(() {
      _images = [
        for (final part in text.split(RegExp(r'[,\s]+')))
          if (int.tryParse(part) != null) ShomoImages.img(int.parse(part)),
      ];
    });
  }

  // ┌──── قائمة الصور ← الكتابة ────┐
  void _writeNumbers() {
    _imageNumbers.text = _numbersText;
  }

  bool get _isEdit => widget.product != null;

  @override
  void dispose() {
    for (final c in [_name, _price, _discount, _order, _description, _imageNumbers]) {
      c.dispose();
    }
    super.dispose();
  }

  // ┌──── اختيار صور من صور المشروع (أكثر من وحدة) ────┐
  // ضغطة = تزيد الصورة · ضغطة ثانية = تنحيها · الرقم = ترتيبها
  Future<void> _pickImages() async {
    final all = [
      for (var i = 1; i <= ShomoImages.last; i++) // ← آخر صورة (style.dart)
        if (i != 85 && i != 86) ShomoImages.img(i),
    ];
    final chosen = [..._images];

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ShomoColors.cream,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => SizedBox(
          height: MediaQuery.of(context).size.height * 0.8,
          child: Column(
            children: [
              // ── فوق: العدد + Done ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${chosen.length} selected',
                        style: ShomoFonts.serif(
                            size: 20, color: ShomoColors.walnut),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Done',
                          style: TextStyle(color: ShomoColors.walnut)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: all.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemBuilder: (_, i) {
                    final path = all[i];
                    final order = chosen.indexOf(path); // -1 = مش مختارة
                    return GestureDetector(
                      onTap: () => setSheet(() {
                        order >= 0 ? chosen.remove(path) : chosen.add(path);
                      }),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ProductImage(path),
                            // ── رقم الصورة ──
                            Positioned(
                              left: 4,
                              bottom: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                color: Colors.black54,
                                child: Text(ShomoImages.numberOf(path),
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 11)),
                              ),
                            ),
                            // ── مختارة؟ إطار + ترتيبها ──
                            if (order >= 0) ...[
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: ShomoColors.walnut, width: 4),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              Positioned(
                                right: 6,
                                top: 6,
                                child: CircleAvatar(
                                  radius: 12,
                                  backgroundColor: ShomoColors.walnut,
                                  child: Text('${order + 1}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true) {
      setState(() => _images = chosen);
      _writeNumbers();
    }
  }

  // ┌──── الحفظ ────┐
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_images.isEmpty) {
      showSnack(context, 'Please choose at least one image');
      return;
    }

    final price = double.parse(_price.text.trim());
    final discount = int.tryParse(_discount.text.trim()) ?? 0;
    final order = int.tryParse(_order.text.trim()) ?? 99;
    final id = widget.product?.id ?? '';

    // ── عليه خصم؟ SaleProduct، وإلا Product عادي (Polymorphism) ──
    final Product product = discount > 0
        ? SaleProduct(
            id: id,
            name: _name.text.trim(),
            image: _images.first, // ← الأولى = الغلاف
            images: _images,
            price: price,
            discount: discount,
            category: _category,
            order: order,
            description: _description.text.trim(),
          )
        : Product(
            id: id,
            name: _name.text.trim(),
            image: _images.first,
            images: _images,
            price: price,
            category: _category,
            order: order,
            description: _description.text.trim(),
          );

    setState(() => _saving = true);
    try {
      final service = ProductStore();
      _isEdit ? await service.update(product) : await service.add(product);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        showSnack(context, 'Could not save: $e');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShomoColors.cream,
      appBar: AppBar(
        backgroundColor: ShomoColors.cream,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ShomoColors.walnut,
        title: Text(
          _isEdit ? 'Edit product' : 'New product',
          style: ShomoFonts.serif(size: 22, color: ShomoColors.walnut),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            // ── الصور (اسحبي يمين/يسار تشوفيهم) ──
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 1.2,
                child: _images.isEmpty
                    ? GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          color: ShomoColors.beige,
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined,
                                  size: 40, color: ShomoColors.walnut),
                              SizedBox(height: 6),
                              Text('Tap to choose images'),
                            ],
                          ),
                        ),
                      )
                    : ProductGallery(_images, key: ValueKey(_images.join())),
              ),
            ),
            const SizedBox(height: 12),

            // ── أرقام الصور بالكتابة + زر الاختيار من الشبكة ──
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _imageNumbers,
                    keyboardType: TextInputType.text,
                    onChanged: _readNumbers,
                    decoration: InputDecoration(
                      labelText: 'Image numbers',
                      hintText: 'e.g. 6, 5, 7',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 56,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ShomoColors.walnut,
                      side: const BorderSide(color: ShomoColors.walnut),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _pickImages,
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: const Text('Choose'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            _field(_name, 'Name', required: true),
            Row(
              children: [
                Expanded(
                  child: _field(_price, 'Price (LYD)',
                      required: true, number: true),
                ),
                const SizedBox(width: 12),
                Expanded(child: _field(_discount, 'Discount %', number: true)),
                const SizedBox(width: 12),
                Expanded(child: _field(_order, 'Order', number: true)),
              ],
            ),
            // ── اختيار القسم ──
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: 'Category',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: [
                  for (final name in CategoryList.names)
                    DropdownMenuItem(value: name, child: Text(name)),
                ],
                onChanged: (v) => setState(() => _category = v!),
              ),
            ),
            _field(_description, 'Description', lines: 3),
            const SizedBox(height: 10),

            // ── زر الحفظ ──
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ShomoColors.walnut,
                  foregroundColor: ShomoColors.cream,
                  shape: const StadiumBorder(),
                ),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: ShomoColors.cream),
                      )
                    : Text(_isEdit ? 'SAVE CHANGES' : 'ADD PRODUCT'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ╔══════════ حقل كتابة (يستعمل ShomoField المشترك) ══════════╗
  Widget _field(
    TextEditingController c,
    String label, {
    bool required = false,
    bool number = false,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ShomoField(
        controller: c,
        label: label,
        required: required,
        number: number,
        lines: lines,
        // ── الخصم لازم بين 0 و 90 ──
        extraCheck: label.startsWith('Discount')
            ? (text) {
                final d = int.tryParse(text) ?? -1;
                return (d < 0 || d > 90) ? '0 – 90' : null;
              }
            : null,
      ),
    );
  }

}

// ╔══════════════════════════════════════════════╗
// ║   Categories (للأدمن)  ← إضافة · تعديل · حذف     ║
// ║   collection 'Categorie' : name · image · tagline ║
// ║                                                ║
// ║   ┌──── الفورم ────┐  Add  ←→  Save changes      ║
// ║   ├──── القايمة ───┤  كل قسم:  ✏️ تعديل  🗑️ حذف   ║
// ╚══════════════════════════════════════════════╝

class NewCategoryPage extends StatefulWidget {
  const NewCategoryPage({super.key});

  @override
  State<NewCategoryPage> createState() => _NewCategoryPageState();
}

class _NewCategoryPageState extends State<NewCategoryPage> {
  GlobalKey<FormState> formstate = GlobalKey<FormState>();
  TextEditingController name = TextEditingController();
  TextEditingController imageNumber = TextEditingController();
  TextEditingController tagline = TextEditingController();
  CollectionReference categorie =
      FirebaseFirestore.instance.collection('Categorie');
  bool isloading = false;

  // ── لو فيه قسم قاعدين نعدلو فيه: رقمه (id) هني ──
  String? editingId; // null = إضافة جديدة

  // ┌──── رقم الصورة ↔ المسار (من ShomoImages) ────┐
  String _imagePath() => ShomoImages.img(int.parse(imageNumber.text.trim()));

  // ┌──── تفريغ الفورم ورجوع لوضع الإضافة ────┐
  void _clearForm() {
    name.clear();
    imageNumber.clear();
    tagline.clear();
    setState(() => editingId = null);
  }

  // ┌──── ١) إضافة (Create) ────┐
  Future<void> addCategorie() async {
    if (!formstate.currentState!.validate()) return;
    setState(() => isloading = true);
    try {
      await categorie.add({
        "name": name.text.trim(),
        "image": _imagePath(),
        "tagline": tagline.text.trim(),
      });
      debugPrint("Categorie Added");
      _clearForm();
      if (mounted) showSnack(context, 'Category added ✨');
    } catch (e) {
      debugPrint("Failed to add Categorie: $e");
      if (mounted) showSnack(context, 'Failed to add category');
    }
    if (mounted) setState(() => isloading = false);
  }

  // ┌──── ٢) تعديل (Update) ────┐
  Future<void> updateCategorie() async {
    if (!formstate.currentState!.validate()) return;
    setState(() => isloading = true);
    try {
      await categorie.doc(editingId).update({
        "name": name.text.trim(),
        "image": _imagePath(),
        "tagline": tagline.text.trim(),
      });
      debugPrint("Categorie Updated");
      _clearForm();
      if (mounted) showSnack(context, 'Category updated ✨');
    } catch (e) {
      debugPrint("Failed to update Categorie: $e");
      if (mounted) showSnack(context, 'Failed to update category');
    }
    if (mounted) setState(() => isloading = false);
  }

  // ┌──── ٣) حذف (Delete) مع تأكيد ────┐
  Future<void> deleteCategorie(String id, String catName) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: ShomoColors.cream,
        title: const Text('Delete category?'),
        content: Text('"$catName" will be removed from the shop.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await categorie.doc(id).delete();
      debugPrint("Categorie Deleted");
      if (editingId == id) _clearForm();
      if (mounted) showSnack(context, 'Category deleted');
    } catch (e) {
      debugPrint("Failed to delete Categorie: $e");
      if (mounted) showSnack(context, 'Failed to delete category');
    }
  }

  // ┌──── ضغطة ✏️ : نعبّو الفورم بالقسم ────┐
  void startEdit(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    name.text = (data['name'] ?? '') as String;
    imageNumber.text = ShomoImages.numberOf((data['image'] ?? '') as String);
    tagline.text = (data['tagline'] ?? '') as String;
    setState(() => editingId = doc.id);
  }

  // ┌──── الأقسام الأربعة الجاهزين مرة وحدة ────┐
  Future<void> addDefaults() async {
    setState(() => isloading = true);
    try {
      for (final c in CategoryList.all) {
        await categorie.add(c.toMap());
      }
      debugPrint("Default categories added");
    } catch (e) {
      debugPrint("Failed to add Categorie: $e");
    }
    if (mounted) setState(() => isloading = false);
  }

  @override
  void dispose() {
    name.dispose();
    imageNumber.dispose();
    tagline.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = editingId != null;

    return Scaffold(
      backgroundColor: ShomoColors.cream,
      appBar: AppBar(
        backgroundColor: ShomoColors.cream,
        foregroundColor: ShomoColors.walnut,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          'CATEGORIES',
          style: ShomoFonts.serif(
              size: 20, letterSpacing: 3, color: ShomoColors.walnut),
        ),
      ),
      body: isloading
          ? const Center(child: Text("loading............"))
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
              children: [
                // ╔══════ الفورم ══════╗
                Text(
                  isEdit ? 'Edit category' : 'New category',
                  style: ShomoFonts.script(size: 34, color: ShomoColors.espresso),
                ),
                const SizedBox(height: 12),
                Form(
                  key: formstate,
                  child: Column(
                    children: [
                      _field(name, 'Enter category name', 'Name'),
                      const SizedBox(height: 14),
                      _field(imageNumber, 'Image number (e.g. 87)', 'Image',
                          number: true),
                      const SizedBox(height: 14),
                      _field(tagline, 'Short sentence', 'Tagline',
                          required: false),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── زر Add أو Save changes ──
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ShomoColors.walnut,
                      foregroundColor: ShomoColors.cream,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: isEdit ? updateCategorie : addCategorie,
                    child: Text(isEdit ? 'Save changes' : 'Add'),
                  ),
                ),
                if (isEdit)
                  TextButton(
                    onPressed: _clearForm,
                    child: const Text('Cancel edit',
                        style: TextStyle(color: ShomoColors.walnut)),
                  ),

                const SizedBox(height: 26),
                const Divider(color: ShomoColors.beige),
                const SizedBox(height: 8),

                // ╔══════ القايمة (من Firestore مباشرة) ══════╗
                Text(
                  'YOUR CATEGORIES',
                  style: ShomoFonts.caps(size: 11, color: ShomoColors.taupe)
                      .copyWith(letterSpacing: 3),
                ),
                const SizedBox(height: 12),
                StreamBuilder<QuerySnapshot>(
                  stream: categorie.snapshots(), // ← يتحدث بروحه
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text('Could not load categories');
                    }
                    if (!snapshot.hasData) {
                      return const Text("loading............");
                    }
                    final docs = snapshot.data!.docs;

                    // ── فاضية؟ زر الأربعة الجاهزين ──
                    if (docs.isEmpty) {
                      return Column(
                        children: [
                          const Text(
                            'No categories in Firebase yet.\n'
                            'The shop is showing the 4 default ones.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: ShomoColors.taupe),
                          ),
                          TextButton(
                            onPressed: addDefaults,
                            child: const Text(
                              'Add the 4 default categories',
                              style: TextStyle(color: ShomoColors.walnut),
                            ),
                          ),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        for (final doc in docs) _categoryRow(doc),
                      ],
                    );
                  },
                ),
              ],
            ),
    );
  }

  // ╔══════════ سطر قسم: صورة · اسم · ✏️ · 🗑️ ══════════╗
  Widget _categoryRow(QueryDocumentSnapshot doc) {
    final c = ShopCategory.fromMap(doc.data() as Map<String, dynamic>);
    final selected = doc.id == editingId;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? ShomoColors.beige : Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          ClipOval(
            child: Image.asset(
              c.image,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Container(width: 48, height: 48, color: ShomoColors.sand),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.label,
                    style: ShomoFonts.caps(
                        size: 12, color: ShomoColors.espresso)),
                if (c.tagline.isNotEmpty)
                  Text(
                    c.tagline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, color: ShomoColors.taupe),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined, color: ShomoColors.walnut),
            onPressed: () => startEdit(doc),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => deleteCategorie(doc.id, c.name),
          ),
        ],
      ),
    );
  }

  // ╔══════════ حقل كتابة (نفس ShomoField + عنوان فوقه) ══════════╗
  Widget _field(
    TextEditingController controller,
    String hint,
    String label, {
    bool number = false,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: ShomoColors.espresso)),
        const SizedBox(height: 6),
        ShomoField(
          controller: controller,
          hint: hint,
          number: number,
          required: required,
          rounded: true, // ← شكل الكبسولة
        ),
      ],
    );
  }

}
