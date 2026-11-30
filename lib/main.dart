import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const VyraApp());

const _background = Color(0xFF0B0B0D);
const _surface = Color(0xFF151517);
const _surfaceRaised = Color(0xFF1D1D20);
const _red = Color(0xFFB52832);
const _redBright = Color(0xFFE04A50);
const _gold = Color(0xFFC9A66B);
const _muted = Color(0xFF9A9898);
const _line = Color(0xFF2A292B);

class VyraApp extends StatelessWidget {
  const VyraApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'VYRA · FARVEX',
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: _background,
          colorScheme: const ColorScheme.dark(
            primary: _redBright,
            secondary: _gold,
            surface: _surface,
            error: Color(0xFFFF7777),
          ),
          dividerColor: _line,
          textTheme: ThemeData.dark().textTheme.apply(
                bodyColor: const Color(0xFFF4F1EF),
                displayColor: const Color(0xFFF4F1EF),
              ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: _surfaceRaised,
            labelStyle: const TextStyle(color: _muted),
            hintStyle: const TextStyle(color: _muted),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: _line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: _line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: _gold, width: 1.2),
            ),
          ),
          snackBarTheme: SnackBarThemeData(
            backgroundColor: _surfaceRaised,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: _surface,
            indicatorColor: _red.withValues(alpha: .19),
            labelTextStyle: WidgetStateProperty.resolveWith((states) =>
                TextStyle(
                  color: states.contains(WidgetState.selected)
                      ? const Color(0xFFF4F1EF)
                      : _muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                )),
          ),
        ),
        home: const MainShell(),
      );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  bool _loaded = false;
  List<Map<String, dynamic>> _products = [];
  List<Map<String, String>> _knowledge = [];
  String _language = 'الدارجة الجزائرية';
  String _tone = 'ودود ومتعاون';
  String _instructions = '';
  bool _emojis = true;
  bool _autoReply = false;

  final _store = TextEditingController();
  final _delivery = TextEditingController();
  final _payment = TextEditingController();
  final _returns = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _store.dispose();
    _delivery.dispose();
    _payment.dispose();
    _returns.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> products = [];
    List<Map<String, String>> knowledge = [];
    try {
      final decoded = jsonDecode(prefs.getString('products') ?? '[]');
      if (decoded is List) {
        products = decoded
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    } catch (_) {
      // A damaged saved value should not prevent the rest of the app opening.
    }
    try {
      final decoded = jsonDecode(prefs.getString('knowledge') ?? '[]');
      if (decoded is List) {
        knowledge = decoded.whereType<Map>().map((item) {
          final entry = Map<String, dynamic>.from(item);
          return <String, String>{
            'q': entry['q']?.toString() ?? '',
            'a': entry['a']?.toString() ?? '',
          };
        }).toList();
      }
    } catch (_) {
      // Keep other locally saved settings available if this value is invalid.
    }
    if (!mounted) return;
    setState(() {
      _products = products;
      _knowledge = knowledge;
      _language = prefs.getString('language') ?? _language;
      _tone = prefs.getString('tone') ?? _tone;
      _instructions = prefs.getString('instructions') ?? '';
      _emojis = prefs.getBool('emojis') ?? true;
      _autoReply = prefs.getBool('autoReply') ?? false;
      _store.text = prefs.getString('store') ?? '';
      _delivery.text = prefs.getString('delivery') ?? '';
      _payment.text = prefs.getString('payment') ?? '';
      _returns.text = prefs.getString('returns') ?? '';
      _loaded = true;
    });
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('products', jsonEncode(_products));
    await prefs.setString('knowledge', jsonEncode(_knowledge));
    await prefs.setString('language', _language);
    await prefs.setString('tone', _tone);
    await prefs.setString('instructions', _instructions);
    await prefs.setBool('emojis', _emojis);
    await prefs.setBool('autoReply', _autoReply);
    await prefs.setString('store', _store.text);
    await prefs.setString('delivery', _delivery.text);
    await prefs.setString('payment', _payment.text);
    await prefs.setString('returns', _returns.text);
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _openTab(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    const titles = ['الرئيسية', 'الرسائل', 'إعدادات VYRA', 'المنتجات', 'المتجر'];
    final pages = <Widget>[
      DashboardPage(
        products: _products.length,
        knowledge: _knowledge.length,
        autoReply: _autoReply,
        onOpen: _openTab,
      ),
      const InboxPage(),
      AiStudioPage(
        language: _language,
        tone: _tone,
        emojis: _emojis,
        autoReply: _autoReply,
        instructions: _instructions,
        onChange: (language, tone, emojis, autoReply, instructions) {
          setState(() {
            _language = language;
            _tone = tone;
            _emojis = emojis;
            _autoReply = autoReply;
            _instructions = instructions;
          });
          _saveAll();
        },
      ),
      ProductsPage(
        products: _products,
        onAdd: (product) {
          setState(() => _products.add(product));
          _saveAll();
          _message('تمت إضافة المنتج وحفظه على هذا الجهاز');
        },
        onDelete: (index) {
          setState(() => _products.removeAt(index));
          _saveAll();
          _message('تم حذف المنتج');
        },
      ),
      MorePage(
        store: _store,
        delivery: _delivery,
        payment: _payment,
        returns: _returns,
        knowledge: _knowledge,
        onSave: _saveAll,
        onAddKnowledge: (question, answer) {
          setState(() => _knowledge.add({'q': question, 'a': answer}));
          _saveAll();
          _message('تم حفظ المعلومة على هذا الجهاز');
        },
        onDeleteKnowledge: (index) {
          setState(() => _knowledge.removeAt(index));
          _saveAll();
          _message('تم حذف المعلومة');
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(title: titles[_tab], onInbox: () => _openTab(1)),
            Expanded(
              child: !_loaded
                  ? const Center(
                      child: CircularProgressIndicator(color: _gold),
                    )
                  : AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(.025, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: KeyedSubtree(
                        key: ValueKey(_tab),
                        child: pages[_tab],
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _openTab,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard_rounded),
              label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.forum_outlined),
              selectedIcon: Icon(Icons.forum_rounded),
              label: 'الرسائل'),
          NavigationDestination(
              icon: _BreathingIcon(),
              selectedIcon: Icon(Icons.auto_awesome, color: _gold),
              label: 'VYRA'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2_rounded),
              label: 'المنتجات'),
          NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront_rounded),
              label: 'المتجر'),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.onInbox});
  final String title;
  final VoidCallback onInbox;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
        child: Row(
          children: [
            Container(
              width: 39,
              height: 39,
              decoration: BoxDecoration(
                color: _red.withValues(alpha: .17),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _red.withValues(alpha: .35)),
              ),
              child: const Icon(Icons.bolt_rounded, color: _redBright, size: 23),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('VYRA',
                    style: TextStyle(
                        fontSize: 14,
                        letterSpacing: 2.4,
                        fontWeight: FontWeight.w900)),
                Text(title,
                    style: const TextStyle(fontSize: 11, color: _muted)),
              ],
            ),
            const Spacer(),
            Text('FARVEX',
                style: TextStyle(
                    color: _gold.withValues(alpha: .86),
                    fontSize: 10,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700)),
            const SizedBox(width: 7),
            IconButton(
              onPressed: onInbox,
              tooltip: 'فتح الرسائل',
              icon: const Icon(Icons.forum_outlined, color: _muted, size: 21),
            ),
          ],
        ),
      );
}

class _BreathingIcon extends StatefulWidget {
  const _BreathingIcon();

  @override
  State<_BreathingIcon> createState() => _BreathingIconState();
}

class _BreathingIconState extends State<_BreathingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: Tween<double>(begin: .94, end: 1.08).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        ),
        child: const Icon(Icons.auto_awesome, color: _gold),
      );
}

class _PageHeader extends StatelessWidget {
  const _PageHeader(this.title, this.subtitle);
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 21),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 25,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.4)),
            const SizedBox(height: 7),
            Text(subtitle,
                style: const TextStyle(
                    fontSize: 13, height: 1.6, color: _muted)),
          ],
        ),
      );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.title, {this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 11, top: 5),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 15,
              decoration: BoxDecoration(
                  color: _gold, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

class _Surface extends StatelessWidget {
  const _Surface({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _line),
        ),
        child: child,
      );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.products,
    required this.knowledge,
    required this.autoReply,
    required this.onOpen,
  });
  final int products;
  final int knowledge;
  final bool autoReply;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          const _PageHeader(
              'مساحة عملك', 'نظرة واضحة على إعدادات متجرك في مكان واحد.'),
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF3B171A), Color(0xFF1A1415), _surface],
              ),
              border: Border.all(color: _red.withValues(alpha: .38)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('إدارة أذكى،\nبخطواتك أنت.',
                          style: TextStyle(
                              fontSize: 23,
                              height: 1.35,
                              fontWeight: FontWeight.w800)),
                    ),
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _red.withValues(alpha: .19),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.bolt, color: _gold, size: 27),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                const Text(
                  'بياناتك محفوظة محلياً على هذا الجهاز.',
                  style: TextStyle(color: Color(0xFFD1C8C6), fontSize: 12),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _Metric(value: '$products', label: 'منتجات'),
                    const SizedBox(width: 25),
                    _Metric(value: '$knowledge', label: 'معلومات محفوظة'),
                    const Spacer(),
                    Icon(
                      autoReply ? Icons.toggle_on : Icons.toggle_off,
                      size: 28,
                      color: autoReply ? _gold : _muted,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  autoReply
                      ? 'الرد التلقائي التجريبي مفعّل محلياً'
                      : 'الرد التلقائي التجريبي متوقف',
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const _SectionLabel('اختصارات'),
          _QuickAction(
            icon: Icons.inventory_2_outlined,
            title: 'كتالوج المنتجات',
            detail: '$products ${products == 1 ? 'منتج محفوظ' : 'منتجات محفوظة'}',
            accent: _redBright,
            onTap: () => onOpen(3),
          ),
          const SizedBox(height: 9),
          _QuickAction(
            icon: Icons.auto_awesome_outlined,
            title: 'تخصيص مساعد VYRA',
            detail: 'اللغة، النبرة، وتعليمات الرد',
            accent: _gold,
            onTap: () => onOpen(2),
          ),
          const SizedBox(height: 9),
          _QuickAction(
            icon: Icons.storefront_outlined,
            title: 'معلومات المتجر',
            detail: 'التوصيل، الدفع، وسياسة الإرجاع',
            accent: const Color(0xFF9BA7B5),
            onTap: () => onOpen(4),
          ),
          const SizedBox(height: 21),
          const _SectionLabel('بكل وضوح'),
          const _Surface(
            padding: EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: _gold, size: 19),
                SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'VYRA حالياً أداة محلية لإدارة معلومات متجرك. لا يوجد اتصال بنموذج ذكاء اصطناعي أو بحساب Instagram، ومفتاح الرد التلقائي إعداد تجريبي فقط.',
                    style: TextStyle(color: _muted, fontSize: 12, height: 1.65),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: _gold)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: _muted)),
        ],
      );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.detail,
    required this.accent,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String detail;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _line),
            ),
            child: Row(
              children: [
                Icon(icon, color: accent, size: 21),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(detail,
                          style: const TextStyle(fontSize: 11, color: _muted)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left, color: _muted, size: 20),
              ],
            ),
          ),
        ),
      );
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: const [
          _PageHeader('الرسائل', 'مكان متابعة محادثات متجرك.'),
          SizedBox(height: 45),
          Icon(Icons.forum_outlined, color: _gold, size: 43),
          SizedBox(height: 17),
          Text('لا توجد محادثات متصلة',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          SizedBox(height: 9),
          Text(
            'صندوق الرسائل غير مربوط حالياً بـ Instagram أو بأي خدمة خارجية. عند توفر ربط فعلي، ستظهر المحادثات هنا.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, height: 1.7, fontSize: 13),
          ),
        ],
      );
}

class AiStudioPage extends StatefulWidget {
  const AiStudioPage({
    super.key,
    required this.language,
    required this.tone,
    required this.emojis,
    required this.autoReply,
    required this.instructions,
    required this.onChange,
  });
  final String language;
  final String tone;
  final bool emojis;
  final bool autoReply;
  final String instructions;
  final Function(String, String, bool, bool, String) onChange;

  @override
  State<AiStudioPage> createState() => _AiStudioPageState();
}

class _AiStudioPageState extends State<AiStudioPage> {
  late String _language = widget.language;
  late String _tone = widget.tone;
  late bool _emojis = widget.emojis;
  late bool _autoReply = widget.autoReply;
  late final TextEditingController _instructions =
      TextEditingController(text: widget.instructions);

  @override
  void didUpdateWidget(covariant AiStudioPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _language = widget.language;
    _tone = widget.tone;
    _emojis = widget.emojis;
    _autoReply = widget.autoReply;
    if (_instructions.text != widget.instructions) {
      _instructions.text = widget.instructions;
    }
  }

  @override
  void dispose() {
    _instructions.dispose();
    super.dispose();
  }

  void _emit() => widget.onChange(
        _language,
        _tone,
        _emojis,
        _autoReply,
        _instructions.text,
      );

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          const _PageHeader(
              'إعدادات VYRA', 'اضبط تفضيلات المساعد واحفظها على جهازك.'),
          const _SectionLabel('أسلوب المساعد'),
          _Surface(
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _language,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'لغة الرد'),
                  items: const [
                    'الدارجة الجزائرية',
                    'العربية الفصحى',
                    'Français',
                    'English',
                  ].map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value, overflow: TextOverflow.ellipsis),
                      )).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _language = value);
                    _emit();
                  },
                ),
                const SizedBox(height: 13),
                DropdownButtonFormField<String>(
                  value: _tone,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'نبرة الحديث'),
                  items: const [
                    'ودود ومتعاون',
                    'احترافي وواضح',
                    'مختصر ومباشر',
                    'مرح وخفيف',
                  ].map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value, overflow: TextOverflow.ellipsis),
                      )).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _tone = value);
                    _emit();
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: _gold,
                  title: const Text('استخدام الرموز التعبيرية',
                      style: TextStyle(fontSize: 13)),
                  value: _emojis,
                  onChanged: (value) {
                    setState(() => _emojis = value);
                    _emit();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('تعليماتك الخاصة'),
          TextField(
            controller: _instructions,
            minLines: 3,
            maxLines: 5,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              hintText: 'اكتب تفضيلاتك أو معلومات إضافية للمساعد…',
              alignLabelWithHint: true,
            ),
            onChanged: (_) => _emit(),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('إعداد تجريبي'),
          _Surface(
            padding: const EdgeInsets.fromLTRB(15, 7, 15, 7),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: _gold,
              title: const Text('الرد التلقائي (تجريبي)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              subtitle: const Text(
                'يحفظ هذا الخيار فقط؛ لا يرسل رسائل ولا يتصل بذكاء اصطناعي.',
                style: TextStyle(color: _muted, height: 1.5, fontSize: 11),
              ),
              value: _autoReply,
              onChanged: (value) {
                setState(() => _autoReply = value);
                _emit();
              },
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'التغييرات تُحفظ محلياً تلقائياً. لا يتصل التطبيق حالياً بنموذج ذكاء اصطناعي.',
            style: TextStyle(color: _muted, fontSize: 11, height: 1.6),
          ),
        ],
      );
}

class ProductsPage extends StatefulWidget {
  const ProductsPage({
    super.key,
    required this.products,
    required this.onAdd,
    required this.onDelete,
  });
  final List<Map<String, dynamic>> products;
  final ValueChanged<Map<String, dynamic>> onAdd;
  final ValueChanged<int> onDelete;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  Future<void> _addProduct() async {
    final name = TextEditingController();
    final price = TextEditingController();
    final stock = TextEditingController();
    final description = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('إضافة منتج'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: name,
                  autofocus: true,
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(labelText: 'اسم المنتج'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'اكتب اسم المنتج'
                      : null,
                ),
                const SizedBox(height: 11),
                TextFormField(
                  controller: price,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'السعر'),
                ),
                const SizedBox(height: 11),
                TextFormField(
                  controller: stock,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'الكمية المتوفرة'),
                ),
                const SizedBox(height: 11),
                TextFormField(
                  controller: description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'وصف المنتج'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              Navigator.pop(dialogContext, <String, dynamic>{
                'name': name.text.trim(),
                'price': price.text.trim(),
                'stock': stock.text.trim(),
                'desc': description.text.trim(),
              });
            },
            child: const Text('حفظ المنتج'),
          ),
        ],
      ),
    );
    name.dispose();
    price.dispose();
    stock.dispose();
    description.dispose();
    if (result != null) widget.onAdd(result);
  }

  Future<void> _confirmDelete(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('حذف المنتج؟'),
        content: Text('سيتم حذف «${widget.products[index]['name']}» من هذا الجهاز.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء')),
          FilledButton.tonal(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('حذف')),
        ],
      ),
    );
    if (confirmed == true) widget.onDelete(index);
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: _PageHeader(
                    'المنتجات',
                    '${widget.products.length} ${widget.products.length == 1 ? 'منتج محفوظ' : 'منتجات محفوظة'}',
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: FilledButton.icon(
                    onPressed: _addProduct,
                    icon: const Icon(Icons.add, size: 19),
                    label: const Text('إضافة'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _red,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.products.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.inventory_2_outlined,
                              color: _gold, size: 42),
                          const SizedBox(height: 14),
                          const Text('كتالوجك يبدأ من هنا',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 7),
                          const Text(
                            'أضف المنتجات لتحتفظ بأسمائها وأسعارها وكمياتها على جهازك.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: _muted, height: 1.6, fontSize: 12),
                          ),
                          const SizedBox(height: 17),
                          OutlinedButton.icon(
                            onPressed: _addProduct,
                            icon: const Icon(Icons.add),
                            label: const Text('إضافة أول منتج'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
                    itemCount: widget.products.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final product = widget.products[index];
                      final name = product['name']?.toString() ?? 'منتج';
                      final price = product['price']?.toString() ?? '';
                      final stock = product['stock']?.toString() ?? '';
                      final description = product['desc']?.toString() ?? '';
                      return _Surface(
                        padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: _red.withValues(alpha: .13),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(Icons.sell_outlined,
                                  color: _redBright, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700)),
                                  if (price.isNotEmpty || stock.isNotEmpty) ...[
                                    const SizedBox(height: 5),
                                    Text(
                                      [
                                        if (price.isNotEmpty) '$price دج',
                                        if (stock.isNotEmpty) 'الكمية: $stock',
                                      ].join('   ·   '),
                                      style: const TextStyle(
                                          color: _gold, fontSize: 11),
                                    ),
                                  ],
                                  if (description.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(description,
                                        style: const TextStyle(
                                            color: _muted,
                                            fontSize: 11,
                                            height: 1.5)),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'حذف المنتج',
                              onPressed: () => _confirmDelete(index),
                              icon: const Icon(Icons.delete_outline,
                                  color: Color(0xFFE06B6B), size: 20),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
}

class MorePage extends StatefulWidget {
  const MorePage({
    super.key,
    required this.store,
    required this.delivery,
    required this.payment,
    required this.returns,
    required this.knowledge,
    required this.onSave,
    required this.onAddKnowledge,
    required this.onDeleteKnowledge,
  });
  final TextEditingController store;
  final TextEditingController delivery;
  final TextEditingController payment;
  final TextEditingController returns;
  final List<Map<String, String>> knowledge;
  final VoidCallback onSave;
  final void Function(String, String) onAddKnowledge;
  final ValueChanged<int> onDeleteKnowledge;

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  Future<void> _addKnowledge() async {
    final question = TextEditingController();
    final answer = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('إضافة سؤال وجواب'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: question,
                  decoration: const InputDecoration(labelText: 'السؤال'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'اكتب السؤال'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: answer,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'الإجابة'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'اكتب الإجابة'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              Navigator.pop(dialogContext,
                  [question.text.trim(), answer.text.trim()]);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    question.dispose();
    answer.dispose();
    if (result != null) widget.onAddKnowledge(result[0], result[1]);
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          const _PageHeader(
              'معلومات المتجر', 'تفاصيل عملية تساعدك على تنظيم إجاباتك.'),
          const _SectionLabel('بيانات أساسية'),
          TextField(
            controller: widget.store,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
                labelText: 'اسم المتجر', hintText: 'مثال: متجر FARVEX'),
            onChanged: (_) => widget.onSave(),
          ),
          const SizedBox(height: 11),
          TextField(
            controller: widget.delivery,
            maxLines: 2,
            decoration: const InputDecoration(
                labelText: 'التوصيل', hintText: 'المناطق، المدة، والتكلفة'),
            onChanged: (_) => widget.onSave(),
          ),
          const SizedBox(height: 11),
          TextField(
            controller: widget.payment,
            maxLines: 2,
            decoration: const InputDecoration(
                labelText: 'طرق الدفع', hintText: 'طرق الدفع المتاحة'),
            onChanged: (_) => widget.onSave(),
          ),
          const SizedBox(height: 11),
          TextField(
            controller: widget.returns,
            maxLines: 2,
            decoration: const InputDecoration(
                labelText: 'الاستبدال والإرجاع',
                hintText: 'اكتب سياسة متجرك بوضوح'),
            onChanged: (_) => widget.onSave(),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              widget.onSave();
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(const SnackBar(
                    content: Text('تم حفظ معلومات المتجر على هذا الجهاز')));
            },
            icon: const Icon(Icons.check_rounded),
            label: const Text('حفظ معلومات المتجر'),
            style: FilledButton.styleFrom(
                backgroundColor: _red,
                minimumSize: const Size.fromHeight(48)),
          ),
          const SizedBox(height: 26),
          _SectionLabel(
            'قاعدة المعرفة',
            trailing: Text('${widget.knowledge.length}',
                style: const TextStyle(color: _gold, fontSize: 12)),
          ),
          const Text(
            'أضف أسئلة شائعة وإجاباتها. تُحفظ محلياً، ولا تُرسل تلقائياً لأي جهة.',
            style: TextStyle(color: _muted, fontSize: 11, height: 1.6),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _addKnowledge,
            icon: const Icon(Icons.add, size: 19),
            label: const Text('إضافة سؤال وجواب'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _gold,
              side: BorderSide(color: _gold.withValues(alpha: .55)),
              minimumSize: const Size.fromHeight(46),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.knowledge.isEmpty)
            const _Surface(
              child: Text('لم تُضف أي أسئلة بعد.',
                  style: TextStyle(color: _muted, fontSize: 12)),
            ),
          for (var index = 0; index < widget.knowledge.length; index++) ...[
            if (index > 0) const SizedBox(height: 9),
            _Surface(
              padding: const EdgeInsets.fromLTRB(15, 13, 10, 13),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.knowledge[index]['q'] ?? '',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(widget.knowledge[index]['a'] ?? '',
                            style: const TextStyle(
                                color: _muted, fontSize: 12, height: 1.6)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف السؤال',
                    onPressed: () => widget.onDeleteKnowledge(index),
                    icon: const Icon(Icons.delete_outline,
                        color: Color(0xFFE06B6B), size: 20),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          const Center(
            child: Text('VYRA · FARVEX',
                style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    letterSpacing: 1.8,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      );
}
