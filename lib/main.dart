import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() => runApp(const BmiBuddyApp());

class BmiBuddyApp extends StatelessWidget {
  const BmiBuddyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BMI Buddy',
        theme: ThemeData(
          useMaterial3: true,
          // Leelawadee UI is installed with Windows and has clear Thai glyphs.
          // Platforms without it fall back to their native sans-serif family.
          fontFamily: 'Leelawadee UI',
          textTheme: const TextTheme(
            bodySmall: TextStyle(fontSize: 12, height: 1.45),
            bodyMedium: TextStyle(fontSize: 14, height: 1.45),
            bodyLarge: TextStyle(fontSize: 16, height: 1.4),
            titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7558F5)),
        ),
        home: const BmiHomePage(),
      );
}

class BmiHomePage extends StatefulWidget {
  const BmiHomePage({super.key});

  @override
  State<BmiHomePage> createState() => _BmiHomePageState();
}

class _BmiHomePageState extends State<BmiHomePage> {
  final _height = TextEditingController(text: '165');
  final _weight = TextEditingController(text: '60');
  double? _bmi;
  bool _hasCalculated = false;

  String get _category {
    final value = _bmi ?? 0;
    if (value < 18.5) return 'น้ำหนักน้อย';
    if (value < 23) return 'สมส่วน';
    if (value < 25) return 'น้ำหนักเกิน';
    if (value < 30) return 'อ้วนระดับ 1';
    return 'อ้วนระดับ 2';
  }

  Color get _resultColor {
    final value = _bmi ?? 22;
    if (value < 18.5) return const Color(0xFF4F9CF9);
    if (value < 23) return const Color(0xFF21B889);
    if (value < 25) return const Color(0xFFF0A42E);
    return const Color(0xFFEF647A);
  }

  void _calculate() {
    final height = double.tryParse(_height.text.trim());
    final weight = double.tryParse(_weight.text.trim());
    if (height == null || weight == null || height <= 0 || weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('กรุณากรอกส่วนสูงและน้ำหนักให้ถูกต้องนะ'),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    setState(() {
      _bmi = weight / ((height / 100) * (height / 100));
      _hasCalculated = true;
    });
  }

  @override
  void dispose() {
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FF),
      body: Stack(children: [
        const Positioned(top: -90, right: -65, child: _GlowOrb(size: 240, color: Color(0xFFFFD7E9))),
        const Positioned(top: 360, left: -105, child: _GlowOrb(size: 205, color: Color(0xFFDDEAFF))),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1320),
              child: LayoutBuilder(builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final calculator = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _heroCard(),
                    const SizedBox(height: 21),
                    const Text('กรอกข้อมูลของคุณ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF292642))),
                    const SizedBox(height: 11),
                    Row(children: [
                      Expanded(child: _numberCard(title: 'ส่วนสูง', unit: 'เซนติเมตร', controller: _height, icon: Icons.height_rounded, tint: const Color(0xFF765DF4))),
                      const SizedBox(width: 12),
                      Expanded(child: _numberCard(title: 'น้ำหนัก', unit: 'กิโลกรัม', controller: _weight, icon: Icons.monitor_weight_outlined, tint: const Color(0xFFFF7897))),
                    ]),
                    const SizedBox(height: 19),
                    _calculateButton(),
                    const SizedBox(height: 21),
                    _resultCard(),
                    const SizedBox(height: 15),
                    _dailyMissionCard(),
                    const SizedBox(height: 15),
                    _foodSuggestionCard(),
                    const SizedBox(height: 17),
                    _tipCard(),
                    const SizedBox(height: 15),
                    const Center(child: Text('BMI เป็นค่าประเมินเบื้องต้น ไม่ใช่การวินิจฉัยโรค', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF88839A), fontSize: 12))),
                  ],
                );
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(wide ? 36 : 22, 12, wide ? 36 : 22, 28),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _topBar(),
                    const SizedBox(height: 22),
                    if (wide)
                      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                        Expanded(flex: 11, child: calculator),
                        const SizedBox(width: 34),
                        const Expanded(flex: 9, child: _AnimatedCatShowcase()),
                      ])
                    else
                      calculator,
                  ]),
                );
              }),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _topBar() => Row(children: [
        Container(width: 45, height: 45, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF9078FF), Color(0xFF6849E7)]), borderRadius: BorderRadius.circular(15), boxShadow: const [BoxShadow(color: Color(0x397658F5), blurRadius: 12, offset: Offset(0, 5))]), child: const Icon(Icons.favorite_rounded, color: Colors.white)),
        const SizedBox(width: 11),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('BMI BUDDY', style: TextStyle(fontSize: 15, letterSpacing: 1.4, fontWeight: FontWeight.w900, color: Color(0xFF312B50))), Text('สุขภาพดี เริ่มที่เข้าใจตัวเอง', style: TextStyle(fontSize: 12, color: Color(0xFF77728A)))]),
        const Spacer(),
        Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .8), borderRadius: BorderRadius.circular(20)), child: const Row(children: [Icon(Icons.wb_sunny_rounded, size: 15, color: Color(0xFFFFB846)), SizedBox(width: 5), Text('วันนี้', style: TextStyle(fontSize: 12, color: Color(0xFF706A87), fontWeight: FontWeight.w700))])),
      ]);

  Widget _heroCard() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 20, 14, 18),
        decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF7960F4), Color(0xFF9B6FF4), Color(0xFFC179E9)]), borderRadius: BorderRadius.circular(27), boxShadow: const [BoxShadow(color: Color(0x477658F5), blurRadius: 20, offset: Offset(0, 10))]),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), borderRadius: BorderRadius.circular(14)), child: const Text('✨  เช็กสุขภาพแบบสนุก ๆ', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
            const SizedBox(height: 12),
            const Text('มาวัด BMI\nไปพร้อมกัน!', style: TextStyle(color: Colors.white, fontSize: 25, height: 1.2, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text('รู้จักร่างกาย แล้วดูแลตัวเอง\nให้แข็งแรงในแบบของคุณ', style: TextStyle(color: Colors.white.withValues(alpha: .92), fontSize: 13, height: 1.5)),
          ])),
          const SizedBox(width: 3),
          const _Mascot(),
        ]),
      );

  Widget _numberCard({required String title, required String unit, required TextEditingController controller, required IconData icon, required Color tint}) => Container(
        padding: const EdgeInsets.fromLTRB(13, 13, 13, 14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(21), border: Border.all(color: const Color(0xFFEDEAF7)), boxShadow: const [BoxShadow(color: Color(0x0B39305E), blurRadius: 13, offset: Offset(0, 5))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Container(width: 30, height: 30, decoration: BoxDecoration(color: tint.withValues(alpha: .12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: tint, size: 17)), const SizedBox(width: 7), Flexible(child: Text(title, style: const TextStyle(color: Color(0xFF48435F), fontWeight: FontWeight.w800, fontSize: 13)))]),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [Expanded(child: TextField(controller: controller, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Color(0xFF302B49)), decoration: const InputDecoration(isDense: true, border: InputBorder.none, contentPadding: EdgeInsets.zero, hintText: '0'))), Text(unit, style: const TextStyle(color: Color(0xFF8A8599), fontSize: 11, fontWeight: FontWeight.w600))]),
        ]),
      );

  Widget _calculateButton() => _PressableButton(onTap: _calculate);

  Widget _resultCard() {
    final shown = _bmi ?? 22.4;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(23), boxShadow: const [BoxShadow(color: Color(0x0D39305E), blurRadius: 15, offset: Offset(0, 6))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Icon(Icons.insights_rounded, color: Color(0xFF7960F4), size: 20), const SizedBox(width: 7), const Text('ผลลัพธ์ BMI ของคุณ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF38334F))), const Spacer(), if (_hasCalculated) const Text('คำนวณแล้ว ✓', style: TextStyle(fontSize: 11, color: Color(0xFF168C6B), fontWeight: FontWeight.w700))]),
        const SizedBox(height: 13),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(shown.toStringAsFixed(1), style: TextStyle(fontSize: 43, height: 1, fontWeight: FontWeight.w900, color: _resultColor)), const SizedBox(width: 10), Padding(padding: const EdgeInsets.only(bottom: 5), child: Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6), decoration: BoxDecoration(color: _resultColor.withValues(alpha: .12), borderRadius: BorderRadius.circular(15)), child: Text(_hasCalculated ? _category : 'ตัวอย่าง • สมส่วน', style: TextStyle(color: _resultColor, fontSize: 12, fontWeight: FontWeight.w800))))]),
        const SizedBox(height: 17),
        _bmiScale(shown),
        const SizedBox(height: 9),
        const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('น้อย', style: TextStyle(fontSize: 10, color: Color(0xFF777287))), Text('สมส่วน', style: TextStyle(fontSize: 10, color: Color(0xFF777287))), Text('เกิน', style: TextStyle(fontSize: 10, color: Color(0xFF777287))), Text('อ้วน', style: TextStyle(fontSize: 10, color: Color(0xFF777287)))]),
      ]),
    );
  }

  Widget _bmiScale(double bmi) => LayoutBuilder(
        builder: (context, constraints) {
          final position = ((bmi.clamp(15, 35) - 15) / 20) * constraints.maxWidth;
          return SizedBox(
            height: 23,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 8,
                  child: Row(
                    children: [
                      for (final color in const [
                        Color(0xFF66B8FF),
                        Color(0xFF47D0A1),
                        Color(0xFFFFC454),
                        Color(0xFFFF8A7B),
                      ])
                        Expanded(
                          child: Container(
                            height: 10,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  left: (position - 7).clamp(0, constraints.maxWidth - 14),
                  top: 1,
                  child: Container(
                    width: 14,
                    height: 23,
                    decoration: BoxDecoration(
                      color: const Color(0xFF38334F),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(color: Color(0x4438334F), blurRadius: 5),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );

  Widget _tipCard() => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFFFF5DB), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFFFE9AE))), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('💡', style: TextStyle(fontSize: 20)), const SizedBox(width: 10), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('รู้ไว้สักนิด', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF735522))), SizedBox(height: 3), Text('ค่า BMI เป็นแนวทางเบื้องต้น ควรพิจารณาร่วมกับสุขภาพและองค์ประกอบร่างกายอื่น ๆ', style: TextStyle(fontSize: 11, height: 1.5, color: Color(0xFF756744)))]))]));

  Widget _dailyMissionCard() {
    final value = _bmi ?? 22.4;
    final praise = !_hasCalculated
        ? 'พร้อมเริ่มต้นดูแลตัวเองแล้ว เก่งมาก!'
        : value < 18.5
            ? 'ดีมากที่หันมาใส่ใจสุขภาพของตัวเอง 💜'
            : value < 23
                ? 'เยี่ยมเลย! รักษานิสัยดูแลตัวเองไว้นะ 🌟'
                : value < 25
                    ? 'ทุกก้าวเล็ก ๆ ที่ทำเพื่อตัวเองมีความหมาย 💛'
                    : 'การเริ่มต้นวันนี้คือความสำเร็จแล้ว 💖';
    final mission = !_hasCalculated
        ? 'ภารกิจ: ลองกรอกข้อมูลแล้วกดคำนวณ BMI ดูนะ'
        : value < 18.5
            ? 'ภารกิจ: ยืดเหยียดเบา ๆ 5 นาที แล้วพักผ่อนให้พอนะ'
            : value < 23
                ? 'ภารกิจ: เดินเล่นหรือยืดเส้น 10 นาทีวันนี้'
                : value < 25
                    ? 'ภารกิจ: พักสายตา ลุกเดินยืดเส้นสัก 5 นาที'
                    : 'ภารกิจ: ขยับร่างกายเบา ๆ 5 นาทีตามจังหวะของคุณ';
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFE9FFF6), Color(0xFFEAF3FF)]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD7F2E9)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .8), borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('🌱', style: TextStyle(fontSize: 20)))),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('คำชม & ภารกิจวันนี้', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF39755E))),
          const SizedBox(height: 4),
          Text(praise, style: const TextStyle(fontSize: 12, height: 1.45, fontWeight: FontWeight.w700, color: Color(0xFF465B65))),
          const SizedBox(height: 3),
          Text(mission, style: const TextStyle(fontSize: 11, height: 1.45, color: Color(0xFF536A71))),
        ])),
      ]),
    );
  }

  Widget _foodSuggestionCard() {
    final value = _bmi ?? 22.4;
    final focus = value < 18.5
        ? 'กินให้ครบมื้อ และเลือกของว่างที่มีประโยชน์ เช่น นมจืดหรือถั่ว'
        : value < 23
            ? 'ลองเติมผักหลากสีและโปรตีนในมื้ออาหารให้ครบ'
            : value < 25
                ? 'เลือกน้ำเปล่า และสลับเมนูต้ม นึ่ง ย่างบ้าง'
                : 'เพิ่มผักและค่อย ๆ ลดเครื่องดื่มหวานหรืออาหารเค็ม';
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFE7E2F5)),
        boxShadow: const [BoxShadow(color: Color(0x0A39305E), blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 34, height: 34, decoration: BoxDecoration(color: const Color(0xFFFFF0D8), borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.restaurant_menu_rounded, size: 19, color: Color(0xFFE5A044))),
          const SizedBox(width: 9),
          const Expanded(child: Text('ไอเดียกินอร่อย ครบหมู่', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF38334F)))),
          const Text('🥗', style: TextStyle(fontSize: 19)),
        ]),
        const SizedBox(height: 11),
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          const _PlateGuide(),
          const SizedBox(width: 12),
          Expanded(child: Text('โฟกัสวันนี้: $focus', style: const TextStyle(fontSize: 11, height: 1.5, fontWeight: FontWeight.w700, color: Color(0xFF665C7B)))),
        ]),
        const SizedBox(height: 11),
        const Divider(height: 1, color: Color(0xFFF0EDF6)),
        const SizedBox(height: 9),
        _mealIdea('เช้า', 'ข้าวต้มปลา + ไข่ + ผลไม้สด'),
        const SizedBox(height: 5),
        _mealIdea('กลางวัน', 'ข้าวกล้อง + ผัก + ไก่ ปลา หรือเต้าหู้'),
        const SizedBox(height: 5),
        _mealIdea('เย็น', 'แกงจืดผัก + โปรตีนที่ชอบ + ข้าว'),
        const SizedBox(height: 8),
        const Text('ไอเดียทั่วไป • เลือกปรับตามความชอบและข้อจำกัดของตัวเอง', style: TextStyle(fontSize: 10, color: Color(0xFF777287))),
      ]),
    );
  }

  Widget _mealIdea(String label, String meal) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 42, padding: const EdgeInsets.symmetric(vertical: 3), decoration: BoxDecoration(color: const Color(0xFFF1ECFF), borderRadius: BorderRadius.circular(7)), child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 9, color: Color(0xFF745CDD), fontWeight: FontWeight.w800))),
        const SizedBox(width: 8),
        Expanded(child: Text(meal, style: const TextStyle(fontSize: 11, height: 1.4, color: Color(0xFF514B63)))),
      ]);
}

class _PlateGuide extends StatelessWidget {
  const _PlateGuide();
  @override
  Widget build(BuildContext context) => Container(
        width: 90,
        height: 62,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(color: const Color(0xFFF7F4FF), borderRadius: BorderRadius.circular(13)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Column(children: [
            Expanded(child: Row(children: [Expanded(child: Container(color: const Color(0xFF7DD5A7))), Expanded(child: Container(color: const Color(0xFF7DD5A7)))])),
            Expanded(child: Row(children: [Expanded(child: Container(color: const Color(0xFF7DD5A7))), Expanded(child: Row(children: [Expanded(child: Container(color: const Color(0xFFFFD477))), Expanded(child: Container(color: const Color(0xFFFF9D9F)))]))])),
            Container(height: 15, color: Colors.white, child: const Center(child: Text('ผัก ½ • ข้าว • โปรตีน', style: TextStyle(fontSize: 7, color: Color(0xFF7D738F), fontWeight: FontWeight.w800)))),
          ]),
        ),
      );
}

enum _CatAccessory { bow, hat, collar }

class _AnimatedCatShowcase extends StatefulWidget {
  const _AnimatedCatShowcase();

  @override
  State<_AnimatedCatShowcase> createState() => _AnimatedCatShowcaseState();
}

class _AnimatedCatShowcaseState extends State<_AnimatedCatShowcase>
    with TickerProviderStateMixin {
  bool _isHovering = false;
  int _pets = 0;
  int _yarnCatches = 0;
  Offset _gaze = Offset.zero;
  Color _furColor = const Color(0xFF9877CD);
  _CatAccessory _accessory = _CatAccessory.bow;
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);
  late final AnimationController _boop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) _boop.reverse();
    });

  @override
  void dispose() {
    _motion.dispose();
    _boop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _motion,
        builder: (context, _) {
          final t = _motion.value;
          final boop = math.sin(math.pi * _boop.value);
          return Container(
            height: 690,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFE8F0), Color(0xFFF0E7FF), Color(0xFFE0F2FF)],
              ),
              borderRadius: BorderRadius.circular(34),
              boxShadow: const [
                BoxShadow(color: Color(0x1D7658D8), blurRadius: 24, offset: Offset(0, 12)),
              ],
            ),
            child: Stack(alignment: Alignment.center, children: [
              Positioned(top: 42, left: 42, child: _sparkle(26, const Color(0xFFFFB949))),
              Positioned(top: 112, right: 50, child: _sparkle(20, const Color(0xFF9A7CF6))),
              Positioned(bottom: 108, left: 52, child: _sparkle(18, const Color(0xFFFF80A5))),
              Positioned(bottom: 80, right: 60, child: _sparkle(25, const Color(0xFFFFB949))),
              Positioned(
                top: 30,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .8), borderRadius: BorderRadius.circular(24)),
                  child: const Text('🧶  ลากไหมพรมมาให้แมวตะปบ!', style: TextStyle(color: Color(0xFF625281), fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ),
              Positioned(top: 77, left: 20, right: 20, child: _catStyleControls()),
              Positioned(
                bottom: 64,
                child: Container(width: 300, height: 42, decoration: BoxDecoration(color: const Color(0xFF8C6AD3).withValues(alpha: .15), borderRadius: BorderRadius.circular(100))),
              ),
              Transform.translate(
                offset: Offset(0, -8 * (0.5 - (t - .5).abs()) * 2 - 38 * boop),
                child: Transform.scale(
                  scale: 1 + .035 * boop,
                  child: Transform.rotate(
                    angle: (t - .5) * .045 + .06 * boop,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      onEnter: (_) => setState(() => _isHovering = true),
                      onExit: (_) => setState(() {
                        _isHovering = false;
                        _gaze = Offset.zero;
                      }),
                      onHover: (event) => setState(() {
                        _gaze = Offset(
                          ((event.localPosition.dx / 390) * 2 - 1).clamp(-1, 1),
                          ((event.localPosition.dy / 430) * 2 - 1).clamp(-1, 1),
                        );
                      }),
                      child: DragTarget<int>(
                        onAcceptWithDetails: (_) {
                          setState(() => _yarnCatches++);
                          _boop.forward(from: 0);
                        },
                        builder: (context, candidates, rejected) => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            setState(() => _pets++);
                            _boop.forward(from: 0);
                          },
                          child: SizedBox(
                            width: 390,
                            height: 430,
                            child: CustomPaint(painter: _ChubbyCatPainter(gaze: _gaze, furColor: _furColor, accessory: _accessory)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 24,
                bottom: 235,
                child: Draggable<int>(
                  data: 1,
                  feedback: const Material(color: Colors.transparent, child: _YarnBall(size: 74)),
                  childWhenDragging: const Opacity(opacity: .3, child: _YarnBall(size: 58)),
                  child: const _YarnBall(size: 58),
                ),
              ),
              Positioned(
                left: 19,
                bottom: 296,
                child: Text('ลากฉันไปหาแมว', style: TextStyle(color: Color(0xFF765783), fontSize: 11, fontWeight: FontWeight.w800)),
              ),
              Positioned(
                bottom: 26,
                child: Text(
                  _yarnCatches > 0
                      ? 'ตะปบไหมพรมได้ $_yarnCatches ครั้งแล้ว! 🎉'
                      : _pets > 0
                          ? 'ขอบคุณที่ลูบ $_pets ครั้งนะ! ❤️'
                      : _isHovering
                          ? 'มองตามเมาส์อยู่… คลิกเพื่อลูบได้เลย!'
                          : t < .5
                              ? 'เหมียว~ ขยับเมาส์มาเล่นกัน 🐾'
                              : 'พุงนุ่ม ๆ พร้อมดูแลสุขภาพ!',
                  style: const TextStyle(color: Color(0xFF72618D), fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
            ]),
          );
        },
      );

  Widget _catStyleControls() => Column(children: [
        Row(children: [
          const Text('🎨 สีขน', style: TextStyle(fontSize: 11, color: Color(0xFF665A7D), fontWeight: FontWeight.w800)),
          const SizedBox(width: 9),
          for (final color in const [Color(0xFF9877CD), Color(0xFFFF8EAA), Color(0xFF70AEEA), Color(0xFFF0A959)])
            GestureDetector(
              onTap: () => setState(() => _furColor = color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 24,
                height: 24,
                margin: const EdgeInsets.only(right: 7),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: _furColor == color ? Colors.white : Colors.transparent, width: 2), boxShadow: [if (_furColor == color) const BoxShadow(color: Color(0x557658D8), blurRadius: 5)]),
                child: _furColor == color ? const Icon(Icons.check_rounded, color: Colors.white, size: 13) : null,
              ),
            ),
          const Spacer(),
          const Text('แต่งตัว', style: TextStyle(fontSize: 11, color: Color(0xFF665A7D), fontWeight: FontWeight.w800)),
          const SizedBox(width: 5),
          _accessoryButton(_CatAccessory.bow, '🎀'),
          _accessoryButton(_CatAccessory.hat, '🎩'),
          _accessoryButton(_CatAccessory.collar, '🔔'),
        ]),
      ]);

  Widget _accessoryButton(_CatAccessory accessory, String icon) => GestureDetector(
        onTap: () => setState(() => _accessory = accessory),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 29,
          height: 27,
          margin: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(color: _accessory == accessory ? const Color(0xFF8068F7) : Colors.white.withValues(alpha: .75), borderRadius: BorderRadius.circular(9), boxShadow: _accessory == accessory ? const [BoxShadow(color: Color(0x337658F5), blurRadius: 6)] : null),
          child: Center(child: Text(icon, style: const TextStyle(fontSize: 14))),
        ),
      );

  Widget _sparkle(double size, Color color) => Icon(Icons.auto_awesome_rounded, size: size, color: color);
}

class _YarnBall extends StatelessWidget {
  const _YarnBall({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFF82AD), Color(0xFFE94D86)]), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), boxShadow: const [BoxShadow(color: Color(0x44863D76), blurRadius: 10, offset: Offset(0, 5))]),
        child: Stack(alignment: Alignment.center, children: [
          Transform.rotate(angle: -.6, child: Container(width: size * .57, height: size * .9, decoration: BoxDecoration(border: Border.all(color: Colors.white.withValues(alpha: .82), width: 3), borderRadius: BorderRadius.circular(size)))),
          Transform.rotate(angle: .6, child: Container(width: size * .35, height: size * .88, decoration: BoxDecoration(border: Border.all(color: const Color(0xFFFFD6E4), width: 3), borderRadius: BorderRadius.circular(size)))),
        ]),
      );
}

class _ChubbyCatPainter extends CustomPainter {
  const _ChubbyCatPainter({required this.gaze, required this.furColor, required this.accessory});

  final Offset gaze;
  final Color furColor;
  final _CatAccessory accessory;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 390;
    final sy = size.height / 430;
    canvas.save();
    canvas.scale(sx, sy);

    final furDark = Color.lerp(furColor, Colors.black, .20)!;
    final furLight = Color.lerp(furColor, Colors.white, .28)!;
    final tail = Paint()..color = furDark..strokeWidth = 34..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    final tailPath = Path()..moveTo(263, 302)..cubicTo(348, 325, 346, 206, 290, 225);
    canvas.drawPath(tailPath, tail);
    canvas.drawCircle(const Offset(287, 225), 17, Paint()..color = furDark);

    final body = Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [furLight, furColor, furDark]).createShader(const Rect.fromLTWH(74, 165, 246, 218));
    canvas.drawOval(const Rect.fromLTWH(72, 177, 248, 205), body);
    final belly = Paint()..color = const Color(0xFFFFF4E9);
    canvas.drawOval(const Rect.fromLTWH(134, 236, 130, 119), belly);

    final earPaint = Paint()..color = furDark;
    final earInner = Paint()..color = const Color(0xFFFFB8CB);
    final leftEar = Path()..moveTo(99, 128)..lineTo(104, 42)..lineTo(167, 103)..close();
    final rightEar = Path()..moveTo(225, 103)..lineTo(287, 42)..lineTo(292, 128)..close();
    canvas.drawPath(leftEar, earPaint);
    canvas.drawPath(rightEar, earPaint);
    canvas.drawPath(Path()..moveTo(119, 104)..lineTo(119, 69)..lineTo(146, 100)..close(), earInner);
    canvas.drawPath(Path()..moveTo(245, 100)..lineTo(273, 69)..lineTo(273, 104)..close(), earInner);

    final head = Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [furLight, furColor]).createShader(const Rect.fromLTWH(87, 79, 217, 210));
    canvas.drawOval(const Rect.fromLTWH(85, 78, 220, 205), head);

    final stripePaint = Paint()..color = furDark..strokeWidth = 10..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(177, 91), const Offset(179, 116), stripePaint);
    canvas.drawLine(const Offset(194, 86), const Offset(195, 111), stripePaint);
    canvas.drawLine(const Offset(210, 91), const Offset(211, 116), stripePaint);

    final white = Paint()..color = const Color(0xFFFFFBF7);
    canvas.drawOval(const Rect.fromLTWH(123, 159, 54, 63), white);
    canvas.drawOval(const Rect.fromLTWH(211, 159, 54, 63), white);
    final eyes = Paint()..color = const Color(0xFF352C45);
    final look = Offset(gaze.dx * 5, gaze.dy * 3);
    canvas.drawCircle(Offset(151 + look.dx, 190 + look.dy), 10, eyes);
    canvas.drawCircle(Offset(237 + look.dx, 190 + look.dy), 10, eyes);
    final glint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(154 + look.dx, 186 + look.dy), 3, glint);
    canvas.drawCircle(Offset(240 + look.dx, 186 + look.dy), 3, glint);

    final cheek = Paint()..color = const Color(0xFFFF9FB8).withValues(alpha: .75);
    canvas.drawOval(const Rect.fromLTWH(101, 209, 43, 20), cheek);
    canvas.drawOval(const Rect.fromLTWH(245, 209, 43, 20), cheek);
    final nose = Paint()..color = const Color(0xFFE8799C);
    canvas.drawPath(Path()..moveTo(188, 205)..quadraticBezierTo(195, 199, 202, 205)..quadraticBezierTo(196, 217, 190, 211)..close(), nose);
    final mouth = Paint()..color = const Color(0xFF59425D)..strokeWidth = 3..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(195, 213), const Offset(195, 223), mouth);
    canvas.drawArc(const Rect.fromLTWH(181, 216, 14, 12), 0, 1.8, false, mouth);
    canvas.drawArc(const Rect.fromLTWH(195, 216, 14, 12), 1.34, 1.8, false, mouth);

    final whisker = Paint()..color = const Color(0xFFFFF9F2)..strokeWidth = 3..strokeCap = StrokeCap.round;
    for (final y in [203.0, 218.0, 232.0]) {
      canvas.drawLine(Offset(119, y), Offset(76, y - 8), whisker);
      canvas.drawLine(Offset(271, y), Offset(314, y - 8), whisker);
    }

    final paws = Paint()..color = furLight;
    canvas.drawOval(const Rect.fromLTWH(95, 340, 88, 54), paws);
    canvas.drawOval(const Rect.fromLTWH(210, 340, 88, 54), paws);
    final pawMark = Paint()..color = const Color(0xFFFFB8CB)..strokeWidth = 4..strokeCap = StrokeCap.round;
    for (final x in [120.0, 145.0, 235.0, 260.0]) {
      canvas.drawLine(Offset(x, 366), Offset(x, 378), pawMark);
    }
    switch (accessory) {
      case _CatAccessory.bow:
        final bowPaint = Paint()..color = const Color(0xFFFF78A5);
        canvas.drawPath(Path()..moveTo(176, 276)..quadraticBezierTo(151, 254, 155, 282)..quadraticBezierTo(162, 296, 178, 284)..close(), bowPaint);
        canvas.drawPath(Path()..moveTo(214, 276)..quadraticBezierTo(239, 254, 235, 282)..quadraticBezierTo(228, 296, 212, 284)..close(), bowPaint);
        canvas.drawCircle(const Offset(195, 280), 9, Paint()..color = const Color(0xFFFFD76E));
      case _CatAccessory.hat:
        final hat = Paint()..color = const Color(0xFFFFC85C);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(148, 75, 94, 33), const Radius.circular(18)), hat);
        canvas.drawOval(const Rect.fromLTWH(135, 99, 120, 16), Paint()..color = const Color(0xFFFF9F69));
        canvas.drawCircle(const Offset(194, 76), 7, Paint()..color = const Color(0xFFFF769B));
      case _CatAccessory.collar:
        final band = Paint()..color = const Color(0xFFFF8EAA)..strokeWidth = 11..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(145, 284), const Offset(245, 284), band);
        canvas.drawCircle(const Offset(195, 301), 11, Paint()..color = const Color(0xFFFFD45F));
        canvas.drawCircle(const Offset(195, 301), 4, Paint()..color = const Color(0xFFFFF6D5));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChubbyCatPainter oldDelegate) => oldDelegate.gaze != gaze || oldDelegate.furColor != furColor || oldDelegate.accessory != accessory;
}

class _PressableButton extends StatefulWidget {
  const _PressableButton({required this.onTap});
  final VoidCallback onTap;
  @override
  State<_PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<_PressableButton> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
          width: double.infinity,
          height: 57,
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF8068F7), Color(0xFF6347E6)]), borderRadius: BorderRadius.circular(19), boxShadow: _pressed ? const [] : const [BoxShadow(color: Color(0xFF4C36B8), offset: Offset(0, 6), blurRadius: 0), BoxShadow(color: Color(0x337658F5), offset: Offset(0, 10), blurRadius: 15)]),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFD86A), size: 19), SizedBox(width: 9), Text('คำนวณ BMI เลย!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)), SizedBox(width: 8), Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 19)]),
        ),
      );
}

class _Mascot extends StatelessWidget {
  const _Mascot();
  @override
  Widget build(BuildContext context) => SizedBox(width: 137, height: 142, child: Stack(alignment: Alignment.center, children: [
        Positioned(top: 12, right: 10, child: _bubble('✦', 20)),
        Positioned(top: 27, left: 5, child: _bubble('•', 17)),
        Positioned(bottom: 9, right: 7, child: _bubble('♥', 15)),
        Positioned(bottom: 7, child: Container(width: 112, height: 22, decoration: BoxDecoration(color: Colors.black.withValues(alpha: .1), borderRadius: BorderRadius.circular(50)))),
        Positioned(bottom: 15, child: Container(width: 96, height: 103, decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFFDF8), Color(0xFFFFD9C4)]), borderRadius: BorderRadius.circular(48), border: Border.all(color: Colors.white, width: 3), boxShadow: const [BoxShadow(color: Color(0x338742AE), blurRadius: 13, offset: Offset(0, 5))]))),
        Positioned(top: 29, child: Row(children: [Container(width: 25, height: 27, decoration: const BoxDecoration(color: Color(0xFFFFE5D1), shape: BoxShape.circle), child: const Center(child: CircleAvatar(radius: 6, backgroundColor: Color(0xFF8B5A4E)))), const SizedBox(width: 47), Container(width: 25, height: 27, decoration: const BoxDecoration(color: Color(0xFFFFE5D1), shape: BoxShape.circle), child: const Center(child: CircleAvatar(radius: 6, backgroundColor: Color(0xFF8B5A4E))))])),
        Positioned(top: 51, child: Container(width: 74, height: 59, decoration: BoxDecoration(color: const Color(0xFFFFF8F1), borderRadius: BorderRadius.circular(28)))),
        Positioned(top: 58, child: Row(children: [Container(width: 7, height: 9, decoration: BoxDecoration(color: const Color(0xFF493444), borderRadius: BorderRadius.circular(6))), const SizedBox(width: 29), Container(width: 7, height: 9, decoration: BoxDecoration(color: const Color(0xFF493444), borderRadius: BorderRadius.circular(6)))])),
        Positioned(top: 72, child: Container(width: 13, height: 9, decoration: const BoxDecoration(color: Color(0xFFE98B91), borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))))),
        Positioned(top: 89, child: Container(width: 45, height: 34, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFA7C0), Color(0xFFFF719A)]), borderRadius: BorderRadius.circular(14)), child: const Center(child: Icon(Icons.favorite_rounded, color: Colors.white, size: 18)))),
        Positioned(top: 3, right: 28, child: Transform.rotate(angle: .42, child: Container(width: 13, height: 24, decoration: BoxDecoration(color: const Color(0xFFFFD86A), borderRadius: BorderRadius.circular(8))))),
      ]));
  Widget _bubble(String text, double size) => Text(text, style: TextStyle(fontSize: size, color: const Color(0xFFFFE080), fontWeight: FontWeight.w900));
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => IgnorePointer(child: Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: .42))));
}
class MyApp extends BmiBuddyApp {
  const MyApp({super.key});
}
