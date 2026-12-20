import 'package:flutter/material.dart';
import '../classes/products.dart';
import '../firebase/shomo_firebase.dart';
import '../parts/home_parts.dart';
import '../parts/product_parts.dart';
import '../style.dart';

// ╔══════════════════════════════════════════════╗
// ║   إتمام الشراء (Checkout)                       ║
// ║   ١) الاسم · الهاتف أو الإيميل · العنوان        ║
// ║   ٢) يأكد الشراء ← تتخزن في Firestore 'orders'   ║
// ║   ٣) يقدر يلغيها خلال 5 ساعات (MyOrdersPage)     ║
// ╚══════════════════════════════════════════════╝

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _form = GlobalKey<FormState>();
  final _user = Session.currentUser;
  late final _name = TextEditingController(text: _user.name);
  late final _email = TextEditingController(text: _user.email);
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _address, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  // ┌──── الهاتف أو الإيميل: واحد منهم يكفي ────┐
  bool get _hasContact =>
      _phone.text.trim().isNotEmpty || _email.text.trim().isNotEmpty;

  // ┌──── تأكيد ← حفظ ← تفريغ السلة ← صفحة طلبياتي ────┐
  Future<void> _confirm() async {
    if (!_form.currentState!.validate()) return;
    if (!_hasContact) {
      showSnack(context, 'Add a phone number or an email — one is enough');
      return;
    }
    final cart = Cart.instance;

    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: ShomoColors.cream,
        title: Text('Confirm your order',
            style: ShomoFonts.serif(size: 26, color: ShomoColors.espresso)),
        content: Text(
            'Total: ${Product.format(cart.total)}\n'
            'You can cancel within ${ShopOrder.cancelWindow.inHours} hours.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Back')),
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: ShomoColors.olive),
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Confirm')),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _saving = true);
    try {
      await OrderStore().place(ShopOrder.fromCart(
        cart,
        uid: _user.uid,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        address: _address.text.trim(),
        note: _note.text.trim(),
      ));
      cart.clear();
      if (!mounted) return;
      showSnack(context, 'Order placed ✨ Thank you!');
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MyOrdersPage()));
    } catch (e) {
      if (mounted) showSnack(context, 'Could not place order: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Cart.instance;
    return Scaffold(
      appBar: AppBar(backgroundColor: ShomoColors.cream),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 30),
          children: [
            // ── العنوان (نفس SectionHeading متع الهوم) ──
            const SectionHeading('ALMOST THERE', 'Checkout'),
            const SizedBox(height: 16),

            // ── ملخص الطلبية: كرت كتاني ──
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: ShomoColors.linen,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                    color: ShomoColors.taupe.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${cart.count} ITEMS',
                            style: ShomoFonts.caps(
                                size: 10, color: ShomoColors.taupe)),
                        if (cart.discount > 0)
                          Text('10% off  −${Product.format(cart.discount)}',
                              style: const TextStyle(fontSize: 12)),
                        if (cart.hasGift)
                          Text('Free gift: ${cart.gift} 🎁',
                              style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(Product.format(cart.total),
                      style: ShomoFonts.serif(
                          size: 30, color: ShomoColors.walnut)),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // ── بيانات الزبون (ShomoField المشترك: شفاف على الكريمي) ──
            _field(_name, 'Full name', Icons.person_outline, required: true),
            _field(_phone, 'Phone', Icons.call_outlined,
                number: true,
                check: (t) => t.length < 9 ? 'Enter a valid number' : null),
            _field(_email, 'Email', Icons.mail_outline,
                check: (t) => t.contains('@') ? null : 'Enter a valid email'),
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 14),
              child: Text('Phone or email — one is enough',
                  style: TextStyle(
                      fontSize: 11.5,
                      color: ShomoColors.espresso.withValues(alpha: 0.55))),
            ),
            _field(_address, 'City & address', Icons.place_outlined,
                required: true),
            _field(_note, 'Note (optional)', Icons.edit_note, lines: 2),
            const SizedBox(height: 10),

            // ── زر التأكيد ──
            SizedBox(
              height: 54,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: ShomoColors.olive,
                    shape: const StadiumBorder()),
                onPressed: _saving ? null : _confirm,
                icon: const Icon(Icons.lock_outline, size: 18),
                label: Text(_saving ? 'Placing…' : 'Confirm order',
                    style: ShomoFonts.caps(size: 12, color: ShomoColors.cream)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon,
          {bool required = false,
          bool number = false,
          int lines = 1,
          String? Function(String)? check}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ShomoField(
          controller: c,
          label: label,
          icon: icon,
          required: required,
          number: number,
          lines: lines,
          extraCheck: check,
        ),
      );
}

// ╔══════════════════════════════════════════════╗
// ║   طلبياتي: الزبون ← طلبياته · الأدمن ← الكل      ║
// ║   إلغاء مسموح 5 ساعات ← بعدها الزر يتقفل          ║
// ╚══════════════════════════════════════════════╝

class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Session.currentUser;
    final isAdmin = user.canManageProducts; // ← الأدمن يشوف الكل
    return Scaffold(
      appBar: AppBar(title: Text(isAdmin ? 'All orders' : 'My orders')),
      body: StreamBuilder<List<ShopOrder>>(
        stream: OrderStore().watchFor(user),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Could not load orders\n${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snap.data!;
          if (orders.isEmpty) {
            return const Center(child: Text('No orders yet'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _OrderCard(orders[i], showCustomer: isAdmin),
          );
        },
      ),
    );
  }
}

// ┌──── كرت طلبية وحدة ────┐
class _OrderCard extends StatelessWidget {
  final ShopOrder order;
  final bool showCustomer; // ← الأدمن يشوف بيانات الزبون
  const _OrderCard(this.order, {this.showCustomer = false});

  static String _date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year}  ${two(d.hour)}:${two(d.minute)}';
  }

  Future<void> _cancel(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Cancel this order?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('No')),
          FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Yes, cancel')),
        ],
      ),
    );
    if (ok == true) await OrderStore().cancel(order.id);
  }

  @override
  Widget build(BuildContext context) {
    final left = order.timeLeft;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ShomoColors.beige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(_date(order.createdAt),
                style: ShomoFonts.caps(size: 10, color: ShomoColors.taupe)),
            const Spacer(),
            Text(order.isCancelled ? 'CANCELLED' : 'PLACED',
                style: ShomoFonts.caps(
                    size: 10,
                    color: order.isCancelled
                        ? Colors.redAccent
                        : ShomoColors.olive)),
          ]),
          // ── بيانات الزبون (للأدمن) ──
          if (showCustomer) ...[
            const SizedBox(height: 8),
            Text(order.name,
                style: ShomoFonts.serif(size: 20, color: ShomoColors.espresso)),
            for (final line in [order.phone, order.email, order.address, order.note])
              if (line.isNotEmpty)
                Text(line,
                    style: const TextStyle(fontSize: 12.5, color: Colors.black54)),
            const Divider(),
          ],
          const SizedBox(height: 6),
          for (final it in order.items)
            Text('• ${it['name']}  —  '
                '${Product.format((it['price'] as num).toDouble())}'),
          if (order.gift.isNotEmpty) Text('• Gift: ${order.gift} 🎁'),
          const SizedBox(height: 6),
          Text('Total: ${Product.format(order.total)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          // ── الإلغاء: 5 ساعات بس ──
          if (order.canCancel)
            OutlinedButton(
              onPressed: () => _cancel(context),
              child: Text('Cancel order  '
                  '(${left.inHours}h ${left.inMinutes % 60}m left)'),
            )
          else if (!order.isCancelled)
            Text('Cancelling is closed after '
                '${ShopOrder.cancelWindow.inHours} hours',
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }
}
