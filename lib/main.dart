import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const VyraApp());

const violet = Color(0xFF9B78FF);
const background = Color(0xFF0B0B10);
const panel = Color(0xFF171720);

class VyraApp extends StatelessWidget {
  const VyraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VYRA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(primary: violet, surface: panel),
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  bool loaded = false;
  bool autoReply = false;
  bool emojis = true;
  String language = 'الدارجة الجزائرية';
  String tone = 'ودود واحترافي';
  String instructions = '';
  final store = TextEditingController();
  final delivery = TextEditingController();
  final payment = TextEditingController();
  final returns = TextEditingController();
  List<Map<String, dynamic>> products = [];
  List<Map<String, String>> knowledge = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedProducts = jsonDecode(prefs.getString('products') ?? '[]') as List;
    final savedKnowledge = jsonDecode(prefs.getString('knowledge') ?? '[]') as List;
    if (!mounted) return;
    setState(() {
      products = savedProducts.map((e) => Map<String, dynamic>.from(e)).toList();
      knowledge = savedKnowledge.map((e) => Map<String, String>.from(e)).toList();
      language = prefs.getString('language') ?? language;
      tone = prefs.getString('tone') ?? tone;
      instructions = prefs.getString('instructions') ?? '';
      autoReply = prefs.getBool('autoReply') ?? false;
      emojis = prefs.getBool('emojis') ?? true;
      store.text = prefs.getString('store') ?? '';
      delivery.text = prefs.getString('delivery') ?? '';
      payment.text = prefs.getString('payment') ?? '';
      returns.text = prefs.getString('returns') ?? '';
      loaded = true;
    });
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('products', jsonEncode(products));
    await prefs.setString('knowledge', jsonEncode(knowledge));
    await prefs.setString('language', language);
    await prefs.setString('tone', tone);
    await prefs.setString('instructions', instructions);
    await prefs.setBool('autoReply', autoReply);
    await prefs.setBool('emojis', emojis);
    await prefs.setString('store', store.text);
    await prefs.setString('delivery', delivery.text);
    await prefs.setString('payment', payment.text);
    await prefs.setString('returns', returns.text);
  }

  void toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    store.dispose();
    delivery.dispose();
    payment.dispose();
    returns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardPage(
        productCount: products.length,
        knowledgeCount: knowledge.length,
        autoReply: autoReply,
        onNavigate: (value) => setState(() => tab = value),
      ),
      const InboxPage(),
      AiPage(
        language: language,
        tone: tone,
        emojis: emojis,
        autoReply: autoReply,
        instructions: instructions,
        onChanged: (l, t, e, a, i) {
          setState(() {
            language = l;
            tone = t;
            emojis = e;
            autoReply = a;
            instructions = i;
          });
          save();
        },
      ),
      ProductsPage(
        products: products,
        onAdd: (product) {
          setState(() => products.add(product));
          save();
        },
        onDelete: (index) {
          setState(() => products.removeAt(index));
          save();
        },
      ),
      MorePage(
        store: store,
        delivery: delivery,
        payment: payment,
        returns: returns,
        knowledge: knowledge,
        onSave: () async {
          await save();
          toast('تم حفظ معلومات المتجر على الجهاز');
        },
        onAddKnowledge: (q, a) {
          setState(() => knowledge.add({'q': q, 'a': a}));
          save();
        },
        onDeleteKnowledge: (index) {
          setState(() => knowledge.removeAt(index));
          save();
        },
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(child: loaded ? pages[tab] : const Center(child: CircularProgressIndicator(color: violet))),
          Positioned(left: 12, top: 12, child: VyraQuickAssistant(products: products, knowledge: knowledge,
            storeInfo: store.text, delivery: delivery.text, payment: payment.text, returnsInfo: returns.text)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF14141C),
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'المحادثات'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: 'VYRA AI'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'المنتجات'),
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'المزيد'),
        ],
      ),
    );
  }
}

class VyraQuickAssistant extends StatefulWidget {
  const VyraQuickAssistant({super.key, required this.products, required this.knowledge, required this.storeInfo, required this.delivery, required this.payment, required this.returnsInfo});
  final List<Map<String, dynamic>> products;
  final List<Map<String, String>> knowledge;
  final String storeInfo, delivery, payment, returnsInfo;
  @override State<VyraQuickAssistant> createState() => _VyraQuickAssistantState();
}
class _VyraQuickAssistantState extends State<VyraQuickAssistant> {
  bool open = false;
  final input = TextEditingController();
  final scroll = ScrollController();
  final messages = <Map<String,String>>[{'role':'assistant','text':'سلام! أنا VYRA. اسألني عن المنتجات أو التوصيل والدفع، أو اطلب مني صياغة رد للعميل.'}];
  @override void dispose(){input.dispose();scroll.dispose();super.dispose();}
  String answer(String raw) {
    final q=raw.toLowerCase();
    for(final k in widget.knowledge){final question=(k['q']??'').toLowerCase();if(question.isNotEmpty&&(q.contains(question)||question.split(' ').any((w)=>w.length>3&&q.contains(w))))return k['a']??'';}
    for(final p in widget.products){final n=(p['name']??'').toString();if(n.isNotEmpty&&q.contains(n.toLowerCase()))return 'المنتج: '+n+'\\nالسعر: '+(p['price']??'').toString()+' دج\\nالمخزون: '+(p['stock']??'').toString()+'\\nالتفاصيل: '+(p['details']??'').toString();}
    if(q.contains('سعر')||q.contains('price')||q.contains('بشحال'))return widget.products.isEmpty?'مازال ما سجلت حتى منتج. أضفه من صفحة المنتجات.':'الأسعار المسجلة:\\n'+widget.products.map((p)=>'- '+(p['name']??'').toString()+': '+(p['price']??'').toString()+' دج، المخزون '+(p['stock']??'').toString()).join('\\n');
    if(q.contains('توصيل')||q.contains('delivery')||q.contains('شحن'))return widget.delivery.isNotEmpty?'معلومات التوصيل:\\n'+widget.delivery:'سياسة التوصيل غير مسجلة بعد. أضفها في معلومات المتجر.';
    if(q.contains('دفع')||q.contains('payment'))return widget.payment.isNotEmpty?'طرق الدفع:\\n'+widget.payment:'طرق الدفع غير مسجلة.';
    if(q.contains('رجع')||q.contains('استبدال')||q.contains('return'))return widget.returnsInfo.isNotEmpty?'سياسة الإرجاع:\\n'+widget.returnsInfo:'سياسة الإرجاع غير مسجلة.';
    if(q.contains('متجر')||q.contains('store'))return widget.storeInfo.isNotEmpty?'معلومات المتجر:\\n'+widget.storeInfo:'أضف معلومات المتجر من صفحة المزيد.';
    if(q.contains('اكتب')||q.contains('صياغ')||q.contains('رد')||q.contains('reply'))return 'اقتراح رد:\\nأهلاً وسهلاً 👋 يسعدنا اهتمامك! أخبرنا بالتفاصيل التي تحتاجها وسنساعدك بكل سرور.\\n\\nأرسل لي رسالة العميل ومعلومات المنتج لأصيغ ردًا أدق.';
    return 'أقدر أبحث في المنتجات والأسعار والمخزون ومعلومات التوصيل والدفع والإرجاع والأسئلة المحفوظة. لم أجد معلومة مؤكدة لهذا السؤال؛ أضفها إلى قاعدة المعرفة حتى لا أخمّن.\\n\\nمساعد محلي تجريبي وليس AI متصلًا.';
  }
  void send(){final t=input.text.trim();if(t.isEmpty)return;setState(()=>messages.addAll([{'role':'user','text':t},{'role':'assistant','text':answer(t)}]));input.clear();WidgetsBinding.instance.addPostFrameCallback((_){if(scroll.hasClients)scroll.animateTo(scroll.position.maxScrollExtent,duration:const Duration(milliseconds:220),curve:Curves.easeOut);});}
  @override Widget build(BuildContext context)=>Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
    InkWell(onTap:()=>setState(()=>open=!open),borderRadius:BorderRadius.circular(30),child:Container(padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:const Color(0xFF211A32),borderRadius:BorderRadius.circular(30),border:Border.all(color:violet.withOpacity(.7)),boxShadow:[BoxShadow(color:violet.withOpacity(.2),blurRadius:14)]),child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.auto_awesome,color:violet),if(!open)const Padding(padding:EdgeInsets.only(left:6),child:Text('VYRA',style:TextStyle(fontWeight:FontWeight.bold)))]))),
    if(open)Container(width:MediaQuery.of(context).size.width*.86,height:400,margin:const EdgeInsets.only(top:8),decoration:BoxDecoration(color:const Color(0xFF15151E),borderRadius:BorderRadius.circular(18),border:Border.all(color:violet.withOpacity(.45)),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.35),blurRadius:20)]),child:Column(children:[
      ListTile(leading:const Icon(Icons.auto_awesome,color:violet),title:const Text('VYRA Assistant'),subtitle:const Text('مساعد داخل التطبيق'),trailing:IconButton(onPressed:()=>setState(()=>open=false),icon:const Icon(Icons.close))),
      Expanded(child:ListView(controller:scroll,padding:const EdgeInsets.all(10),children:messages.map((m)=>Align(alignment:m['role']=='user'?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(10),constraints:const BoxConstraints(maxWidth:280),decoration:BoxDecoration(color:m['role']=='user'?const Color(0xFF302343):const Color(0xFF22222C),borderRadius:BorderRadius.circular(13)),child:Text(m['text']??'',style:const TextStyle(fontSize:13)))).toList())),
      Padding(padding:const EdgeInsets.all(8),child:Row(children:[Expanded(child:TextField(controller:input,onSubmitted:(_)=>send(),minLines:1,maxLines:3,decoration:InputDecoration(hintText:'اسأل VYRA...',filled:true,fillColor:const Color(0xFF20202A),border:OutlineInputBorder(borderRadius:BorderRadius.circular(13),borderSide:BorderSide.none)))),IconButton(onPressed:send,icon:const Icon(Icons.send,color:violet))]))
    ]))
  ]);
}

class PageHeader extends StatelessWidget {
  const PageHeader(this.title, this.subtitle, {super.key});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(color: Colors.white60)),
          ],
        ),
      );
}

class AppPanel extends StatelessWidget {
  const AppPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(.06)),
        ),
        child: child,
      );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.productCount,
    required this.knowledgeCount,
    required this.autoReply,
    required this.onNavigate,
  });

  final int productCount;
  final int knowledgeCount;
  final bool autoReply;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: violet, size: 32),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('VYRA', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 21, letterSpacing: 2)),
                  Text('by FARVEX', style: TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          AppPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('مساعد متجرك الذكي', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('جهّز بيانات متجرك لتجربة مساعد المبيعات.', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(Icons.circle, size: 10, color: autoReply ? Colors.green : Colors.orange),
                    const SizedBox(width: 8),
                    Text(autoReply ? 'الرد التلقائي مفعّل محلياً' : 'الرد التلقائي متوقف'),
                  ],
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(child: _StatCard('المنتجات', '$productCount', Icons.inventory_2)),
              const SizedBox(width: 10),
              Expanded(child: _StatCard('المعرفة', '$knowledgeCount', Icons.menu_book)),
              const SizedBox(width: 10),
              const Expanded(child: _StatCard('Instagram', 'غير متصل', Icons.link)),
            ],
          ),
          const SizedBox(height: 16),
          const AppPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('خطوات البدء', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                Text('1. أضف المنتجات وأسعارها'),
                SizedBox(height: 8),
                Text('2. أدخل معلومات المتجر'),
                SizedBox(height: 8),
                Text('3. خصص شخصية VYRA'),
                SizedBox(height: 8),
                Text('4. اختبر الإعدادات قبل ربط Instagram'),
              ],
            ),
          ),
          AppPanel(
            child: Wrap(
              spacing: 8,
              children: [
                ActionChip(label: const Text('إعداد AI'), onPressed: () => onNavigate(2)),
                ActionChip(label: const Text('إضافة منتج'), onPressed: () => onNavigate(3)),
                ActionChip(label: const Text('معلومات المتجر'), onPressed: () => onNavigate(4)),
              ],
            ),
          ),
        ],
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.value, this.icon);
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: violet, size: 19),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.white60)),
          ],
        ),
      );
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader('المحادثات', 'Inbox · متابعة العملاء'),
            AppPanel(
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.forum_outlined, size: 42, color: violet),
                    SizedBox(height: 12),
                    Text('لا توجد محادثات بعد'),
                    SizedBox(height: 6),
                    Text(
                      'ستظهر المحادثات بعد ربط قناة الرسائل بالخادم.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class AiPage extends StatefulWidget {
  const AiPage({
    super.key,
    required this.language,
    required this.tone,
    required this.emojis,
    required this.autoReply,
    required this.instructions,
    required this.onChanged,
  });

  final String language;
  final String tone;
  final bool emojis;
  final bool autoReply;
  final String instructions;
  final void Function(String, String, bool, bool, String) onChanged;

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  late String language;
  late String tone;
  late bool emojis;
  late bool autoReply;
  late final TextEditingController instructions;

  @override
  void initState() {
    super.initState();
    language = widget.language;
    tone = widget.tone;
    emojis = widget.emojis;
    autoReply = widget.autoReply;
    instructions = TextEditingController(text: widget.instructions);
  }

  @override
  void dispose() {
    instructions.dispose();
    super.dispose();
  }

  void emit() => widget.onChanged(language, tone, emojis, autoReply, instructions.text);

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const PageHeader('VYRA AI Studio', 'خصّص مساعدك بدون برمجة'),
          DropdownButtonFormField<String>(
            value: language,
            decoration: const InputDecoration(labelText: 'لغة الرد'),
            items: ['الدارجة الجزائرية', 'العربية الفصحى', 'Français', 'English']
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => language = value);
              emit();
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: tone,
            decoration: const InputDecoration(labelText: 'أسلوب الرد'),
            items: ['ودود واحترافي', 'مختصر ومباشر', 'مقنع للبيع', 'هادئ ورسمي']
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => tone = value);
              emit();
            },
          ),
          SwitchListTile(
            value: emojis,
            onChanged: (value) {
              setState(() => emojis = value);
              emit();
            },
            title: const Text('استخدام الإيموجي'),
          ),
          SwitchListTile(
            value: autoReply,
            onChanged: (value) {
              setState(() => autoReply = value);
              emit();
            },
            title: const Text('تفعيل الرد التلقائي التجريبي'),
            subtitle: const Text('محلي فقط — لا يرسل رسائل Instagram'),
          ),
          TextField(
            controller: instructions,
            maxLines: 4,
            onChanged: (_) => emit(),
            decoration: const InputDecoration(
              labelText: 'تعليمات إضافية',
              hintText: 'مثال: لا تخمّن الأسعار، واسأل عن المقاس واللون.',
            ),
          ),
          const SizedBox(height: 14),
          AppPanel(
            child: Text('اللغة: $language\nالأسلوب: $tone\nالإيموجي: ${emojis ? "مفعّل" : "متوقف"}'),
          ),
        ],
      );
}

class ProductsPage extends StatelessWidget {
  const ProductsPage({
    super.key,
    required this.products,
    required this.onAdd,
    required this.onDelete,
  });

  final List<Map<String, dynamic>> products;
  final ValueChanged<Map<String, dynamic>> onAdd;
  final ValueChanged<int> onDelete;

  void addProduct(BuildContext context) {
    final name = TextEditingController();
    final price = TextEditingController();
    final stock = TextEditingController();
    final details = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('منتج جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم المنتج')),
              TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعر بالدينار')),
              TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المخزون')),
              TextField(controller: details, decoration: const InputDecoration(labelText: 'تفاصيل المنتج')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (name.text.trim().isNotEmpty) {
                onAdd({
                  'name': name.text.trim(),
                  'price': price.text.trim(),
                  'stock': stock.text.trim(),
                  'details': details.text.trim(),
                });
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const Expanded(child: PageHeader('المنتجات', 'كتالوج متجرك')),
                IconButton(
                  onPressed: () => addProduct(context),
                  icon: const Icon(Icons.add_circle, color: violet, size: 30),
                ),
              ],
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.inventory_2_outlined, size: 44, color: violet),
                        const SizedBox(height: 10),
                        const Text('كتالوجك فارغ'),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => addProduct(context),
                          icon: const Icon(Icons.add),
                          label: const Text('إضافة منتج'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return AppPanel(
                        child: Row(
                          children: [
                            const Icon(Icons.sell_outlined, color: violet),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${product['name']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text('${product['price']} DZD · المخزون ${product['stock']}',
                                      style: const TextStyle(color: violet)),
                                  Text('${product['details']}', style: const TextStyle(color: Colors.white54)),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => onDelete(index),
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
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

class MorePage extends StatelessWidget {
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

  void addKnowledgeDialog(BuildContext context) {
    final question = TextEditingController();
    final answer = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة سؤال متكرر'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: question, decoration: const InputDecoration(labelText: 'سؤال العميل')),
            TextField(controller: answer, maxLines: 3, decoration: const InputDecoration(labelText: 'الإجابة المعتمدة')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (question.text.trim().isNotEmpty && answer.text.trim().isNotEmpty) {
                onAddKnowledge(question.text.trim(), answer.text.trim());
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const PageHeader('المزيد', 'إدارة معلومات VYRA'),
          const Text('معلومات المتجر', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(controller: store, decoration: const InputDecoration(labelText: 'اسم المتجر ووصفه')),
          const SizedBox(height: 10),
          TextField(controller: delivery, decoration: const InputDecoration(labelText: 'سياسة التوصيل')),
          const SizedBox(height: 10),
          TextField(controller: payment, decoration: const InputDecoration(labelText: 'طرق الدفع')),
          const SizedBox(height: 10),
          TextField(controller: returns, decoration: const InputDecoration(labelText: 'الاستبدال والإرجاع')),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: onSave, icon: const Icon(Icons.save), label: const Text('حفظ معلومات المتجر')),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: Text('قاعدة معرفة المتجر', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
              IconButton(
                onPressed: () => addKnowledgeDialog(context),
                icon: const Icon(Icons.add_circle, color: violet),
              ),
            ],
          ),
          if (knowledge.isEmpty) const AppPanel(child: Text('لم تضف أسئلة بعد.')),
          for (var index = 0; index < knowledge.length; index++)
            AppPanel(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(knowledge[index]['q'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(knowledge[index]['a'] ?? '', style: const TextStyle(color: Colors.white60)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => onDeleteKnowledge(index),
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          const AppPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('عن VYRA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                SizedBox(height: 5),
                Text('Virtual Yield & Response Assistant', style: TextStyle(color: Colors.white60)),
                SizedBox(height: 5),
                Text('FARVEX product · Local prototype', style: TextStyle(color: violet, fontSize: 12)),
              ],
            ),
          ),
        ],
      );
}
