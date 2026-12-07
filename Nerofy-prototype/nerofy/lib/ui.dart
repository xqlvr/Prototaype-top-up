import 'package:flutter/material.dart';
import 'data.dart';

const kBg = Color(0xFFFFFFFF), kBg2 = Color(0xFFF5F6F8), kText = Color(0xFF17191F);
const kSub = Color(0xFF858B98), kAccent = Color(0xFF4778E8), kBorder = Color(0xFFE9EBEF);
const kOk = Color(0xFF22A06B), kErr = Color(0xFFDC5555);

Widget gap(double h) => SizedBox(height: h);
Widget title(String t) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(t, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)));
void toast(BuildContext c, String m) => ScaffoldMessenger.of(c)
    .showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));

class Box extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;
  final bool border;
  const Box({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.color = kBg2, this.border = false});
  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: padding,
            decoration: border ? BoxDecoration(border: Border.all(color: kAccent, width: 1.5), borderRadius: BorderRadius.circular(18)) : null,
            child: child,
          ),
        ),
      );
}

class Btn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool secondary;
  final Color? color;
  const Btn(this.label, this.onTap, {super.key, this.secondary = false, this.color});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: secondary ? kBg2 : (color ?? kAccent),
            foregroundColor: secondary ? kText : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      );
}

class Pg extends StatelessWidget {
  final String t;
  final Widget body;
  final Widget? bottom;
  final List<Widget>? actions;
  final bool back;
  const Pg(this.t, this.body, {super.key, this.bottom, this.actions, this.back = true});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          title: Text(t, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          centerTitle: true,
          backgroundColor: kBg,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: back,
          actions: actions,
        ),
        body: SafeArea(child: body),
        bottomNavigationBar: bottom == null ? null : SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), child: bottom)),
      );
}

class Field extends StatelessWidget {
  final TextEditingController c;
  final String label;
  final bool obscure;
  final String? Function(String?)? v;
  final TextInputType? kb;
  const Field(this.c, this.label, {super.key, this.obscure = false, this.v, this.kb});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c, obscureText: obscure, validator: v, keyboardType: kb,
          decoration: InputDecoration(
            labelText: label, filled: true, fillColor: kBg2,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
      );
}

class StatusChip extends StatelessWidget {
  final String s;
  const StatusChip(this.s, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = s == 'success' ? kOk : (s == 'failed' ? kErr : (s == 'expired' ? kSub : kAccent));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.withOpacity(.12), borderRadius: BorderRadius.circular(20)),
      child: Text(statusLabel[s] ?? s, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyState(this.icon, this.text, {super.key});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: kSub),
            gap(12),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: kSub)),
          ]),
        ),
      );
}

class DemoBanner extends StatelessWidget {
  final String text;
  const DemoBanner({super.key, this.text = 'DEMO: semua pembayaran & top up hanya simulasi. Tidak ada uang atau item game nyata.'});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: kAccent.withOpacity(.08), borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          const Icon(Icons.info_outline, size: 18, color: kAccent),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: kAccent))),
        ]),
      );
}

class Skel extends StatelessWidget {
  const Skel({super.key});
  @override
  Widget build(BuildContext context) => Container(decoration: BoxDecoration(color: kBg2, borderRadius: BorderRadius.circular(18)));
}

class GameArt extends StatelessWidget {
  final Game g;
  final double icon;
  final BorderRadius br;
  const GameArt(this.g, {super.key, this.icon = 44, this.br = const BorderRadius.vertical(top: Radius.circular(18))});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: br,
        child: SizedBox.expand(
          child: Image.asset(
            g.image, fit: BoxFit.cover, cacheWidth: 480,
            errorBuilder: (c, e, s) => Container(
              decoration: BoxDecoration(gradient: LinearGradient(colors: [g.color.withOpacity(.95), g.color.withOpacity(.65)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
              child: Center(child: Icon(g.icon, size: icon, color: Colors.white)),
            ),
          ),
        ),
      );
}

class KV extends StatelessWidget {
  final String k, v;
  const KV(this.k, this.v, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(k, style: const TextStyle(color: kSub))),
          Flexible(child: Text(v, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}
