import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'db.dart';
import 'score.dart';

final si = ValueNotifier(true);
String t(Map m) => m[si.value ? 'si' : 'en'] as String;
String l(String s, String e) => si.value ? s : e;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.open();
  final courses = jsonDecode(await rootBundle.loadString('assets/courses.json')) as List;
  runApp(ValueListenableBuilder(
      valueListenable: si,
      builder: (_, __, ___) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SECRET SOLUTIONS LEARNING',
          theme: ThemeData(
              colorSchemeSeed: const Color(0xFF22B8F0),
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF0B1230)),
          home: Home(courses))));
}

class Home extends StatefulWidget {
  const Home(this.courses, {super.key});
  final List courses;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Set<String> done = {};
  String q = '';
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final d = await Store.done();
    if (mounted) setState(() => done = d);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.courses.fold<int>(0, (n, c) => n + (c['lessons'] as List).length);
    final shown = widget.courses.where(
        (c) => jsonEncode(c).toLowerCase().contains(q.toLowerCase()));
    return Scaffold(
      appBar: AppBar(title: const Text('SECRET SOLUTIONS'), actions: [
        TextButton(
            onPressed: () => si.value = !si.value,
            child: Text(l('English', 'සිංහල')))
      ]),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                Text(l('ඔබේ ප්‍රගතිය: ${done.length}/$total පාඩම්',
                    'Your progress: ${done.length}/$total lessons')),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: total == 0 ? 0 : done.length / total),
                TextField(
                    onChanged: (v) => setState(() => q = v),
                    decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: l('සොයන්න', 'Search'))),
                for (final c in shown)
                  Card(
                      child: ExpansionTile(title: Text(t(c['title'])), children: [
                    for (final x in c['lessons'])
                      ListTile(
                          leading: Icon(done.contains(x['id'])
                              ? Icons.check_circle
                              : Icons.menu_book),
                          title: Text(t(x['title'])),
                          onTap: () async {
                            await Navigator.push(context,
                                MaterialPageRoute(builder: (_) => Lesson(x)));
                            load();
                          }),
                    ListTile(
                        leading: const Icon(Icons.quiz),
                        title: Text(l('විභාගය', 'Exam')),
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => Exam(c))))
                  ])),
              ]))),
    );
  }
}

class Lesson extends StatelessWidget {
  const Lesson(this.x, {super.key});
  final Map x;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(t(x['title']))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SelectableText(t(x['body']), style: const TextStyle(fontSize: 17, height: 1.6)),
        const SizedBox(height: 16),
        SelectableText(x['code'], style: const TextStyle(fontFamily: 'monospace')),
        const SizedBox(height: 24),
        FilledButton(
            onPressed: () async {
              await Store.complete(x['id']);
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(l('පාඩම අවසන්', 'Mark as done'))),
      ]));
}

class Exam extends StatefulWidget {
  const Exam(this.c, {super.key});
  final Map c;
  @override
  State<Exam> createState() => _ExamState();
}

class _ExamState extends State<Exam> {
  final picked = <int, int>{};
  int? result;
  @override
  Widget build(BuildContext context) {
    final qs = widget.c['quiz'] as List;
    return Scaffold(
        appBar: AppBar(title: Text(l('විභාගය', 'Exam'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          for (var i = 0; i < qs.length; i++) ...[
            Text(t(qs[i]['q'])),
            Wrap(spacing: 8, children: [
              for (var j = 0; j < (qs[i]['o'] as List).length; j++)
                ChoiceChip(
                    label: Text(qs[i]['o'][j]),
                    selected: picked[i] == j,
                    onSelected: result != null
                        ? null
                        : (_) => setState(() => picked[i] = j))
            ]),
            if (result != null)
              Text('${l('නිවැරදි පිළිතුර', 'Answer')}: ${qs[i]['o'][qs[i]['a']]}'),
            const SizedBox(height: 20),
          ],
          FilledButton(
              onPressed: picked.length < qs.length || result != null
                  ? null
                  : () async {
                      final s = score(qs, picked);
                      await Store.attempt(widget.c['id'], s);
                      if (mounted) setState(() => result = s);
                    },
              child: Text(result == null
                  ? l('පිළිතුරු යවන්න', 'Submit')
                  : '$result% ${result! >= 60 ? l('සමත්', 'Passed') : l('අසමත්', 'Failed')}'))
        ]));
  }
}
