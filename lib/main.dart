import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const PythonHostApp());

class PythonHostApp extends StatelessWidget {
  const PythonHostApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'استضافة بايثون',
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff00c8e8),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xff101827),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xff101827),
            centerTitle: true,
          ),
        ),
        home: const RunnerPage(),
      );
}

class RunnerPage extends StatefulWidget {
  const RunnerPage({super.key});
  @override
  State<RunnerPage> createState() => _RunnerPageState();
}

class _RunnerPageState extends State<RunnerPage> {
  static const _python = MethodChannel('app.python_host/python');
  final _code = TextEditingController(
    text: "print('مرحبا بالعالم')\\nfor i in range(5):\\n    print(f'الرقم: {i}')",
  );
  String _output = 'النتائج ستظهر هنا...';
  bool _running = false;
  bool _isError = false;

  Future<void> _run() async {
    if (_code.text.trim().isEmpty) {
      setState(() { _output = 'اكتب كود بايثون أولاً.'; _isError = true; });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() { _running = true; _output = 'جارٍ تنفيذ الكود...'; _isError = false; });
    try {
      final result = await _python.invokeMapMethod<String, dynamic>(
        'runCode', {'code': _code.text});
      if (!mounted) return;
      final output = (result?['output'] ?? '').toString();
      final error = (result?['error'] ?? '').toString();
      setState(() {
        _output = error.isNotEmpty ? error : (output.isEmpty ? '(تم التنفيذ دون مخرجات)' : output);
        _isError = error.isNotEmpty;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() { _output = 'تعذر تشغيل بايثون: ${e.message ?? e.code}'; _isError = true; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _output = 'حدث خطأ: $e'; _isError = true; });
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  void dispose() { _code.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('🐍 استضافة بايثون',
              style: TextStyle(fontWeight: FontWeight.bold))),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xff19263a),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xff29435c))),
                  child: const Text(
                    'اكتب كود Python وشغّله مباشرة على جهازك. لا يحتاج التطبيق إلى اتصال بالإنترنت.',
                    style: TextStyle(height: 1.5)),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  const Expanded(child: Text('محرر الأكواد',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                  IconButton(tooltip: 'مسح الكود', onPressed: () => _code.clear(),
                    icon: const Icon(Icons.delete_outline)),
                ]),
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    color: const Color(0xff0a1220),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xff29435c))),
                  child: TextField(
                    controller: _code, expands: true, minLines: null, maxLines: null,
                    keyboardType: TextInputType.multiline,
                    textAlign: TextAlign.left, textDirection: TextDirection.ltr,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 14,
                      height: 1.5, color: Color(0xffa7f3b4)),
                    decoration: const InputDecoration(
                      hintText: 'اكتب كود بايثون هنا...',
                      hintStyle: TextStyle(color: Colors.white38),
                      contentPadding: EdgeInsets.all(14), border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _running ? null : _run,
                  icon: _running
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.play_arrow_rounded),
                  label: Text(_running ? 'جارٍ التنفيذ...' : 'تشغيل الكود'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: const Color(0xff008da8)),
                ),
                const SizedBox(height: 22),
                Row(children: [
                  const Expanded(child: Text('نافذة النتائج',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                  TextButton.icon(
                    onPressed: () => setState(() { _output = 'تم مسح النتائج.'; _isError = false; }),
                    icon: const Icon(Icons.cleaning_services_outlined),
                    label: const Text('مسح')),
                ]),
                Container(
                  constraints: const BoxConstraints(minHeight: 150),
                  width: double.infinity, padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xff080e19),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xff29435c))),
                  child: SelectableText(_output,
                    textDirection: TextDirection.ltr, textAlign: TextAlign.left,
                    style: TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.5,
                      color: _isError ? const Color(0xffff6b6b) : const Color(0xffffd166))),
                ),
                const SizedBox(height: 12),
                const Text(
                  'تنبيه: شغّل الأكواد التي تثق بها فقط. الكود يعمل محليًا بصلاحيات التطبيق وقد يستطيع الوصول إلى ملفاته.',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
        ),
      );
}
