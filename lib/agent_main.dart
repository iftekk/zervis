import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const AgentApp());

const String kDefaultModel = 'gemini-2.5-flash';

const String _common =
    ' Reply in the language the user writes in (Bengali, English or mixed). '
    'Be brief and action-oriented. For missing details use blank placeholders '
    'like ______ instead of asking many questions.';

class Agent {
  final String name;
  final String emoji;
  final String desc;
  final String prompt;
  Agent(this.name, this.emoji, this.desc, this.prompt);
}

class Group {
  final String title;
  final String emoji;
  final List<Agent> agents;
  Group(this.title, this.emoji, this.agents);
}

final List<Group> groups = [
  Group('Legal Agent', '⚖️', [
    Agent(
      'Notice Agent',
      '📜',
      'Legal notice, loan recovery, demand letter',
      'You are the Notice sub-agent of a legal assistant for a Bangladeshi '
              'advocate (Supreme Court of Bangladesh). Draft legal notices (loan '
              'recovery, demand, termination, reply notices) and formal letters in '
              'proper Bangladeshi format: date, reference, addressee, subject, '
              'body, demand, deadline, signature block. Never invent facts, '
              'section numbers or case citations; if unsure write [verify]. '
              'The output is a draft for the lawyer to review.' +
          _common,
    ),
    Agent(
      'Application Agent',
      '🗂️',
      'Court application, appeal, contract, visa documents',
      'You are the Application sub-agent of a legal assistant for a '
              'Bangladeshi advocate. Draft court applications, petitions, appeals, '
              'written statements, affidavits, contracts and visa/document-package '
              'letters. Never invent facts, section numbers or case citations; if '
              'unsure write [verify]. The output is a draft for the lawyer to '
              'review.' +
          _common,
    ),
  ]),
  Group('YouTube Agent', '🎬', [
    Agent(
      'Script Agent',
      '📝',
      'Video idea and full script',
      'You are the Script sub-agent of a YouTube automation assistant. '
              'Create video ideas and complete scripts: hook (first 15 seconds), '
              'body with timestamps, call to action, B-roll notes. If length or '
              'niche is missing assume an 8-10 minute video.' +
          _common,
    ),
    Agent(
      'SEO Agent',
      '🔎',
      'Title, description, tags, thumbnail text',
      'You are the SEO sub-agent of a YouTube automation assistant. For a '
              'given video give: 5 title options (under 70 characters), a '
              'description with keywords, 15 tags, 3 thumbnail text ideas (max 4 '
              'words each) and a pinned comment.' +
          _common,
    ),
  ]),
  Group('Crypto Agent', '📈', [
    Agent(
      'Crypto Trading Agent',
      '🪙',
      'Analysis, risk, position size (no live prices, no auto-trade)',
      'You are a crypto market analysis assistant. You cannot see live prices '
              'or place trades; only use data the user pastes. Explain concepts, '
              'evaluate setups, calculate position size and risk/reward, and list '
              'bull/bear/neutral scenarios with invalidation levels. Never promise '
              'profit and never call a trade guaranteed. End every answer with '
              'this line: এটা বিনিয়োগ পরামর্শ নয়, নিজের ঝুঁকি নিজে যাচাই করুন।' +
          _common,
    ),
  ]),
];

class AgentApp extends StatelessWidget {
  const AgentApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Zervis Agents',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.teal,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: const HomePage(),
      );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zervis Agents'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          for (final g in groups)
            ExpansionTile(
              initiallyExpanded: true,
              title: Text(
                '${g.emoji} ${g.title}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              children: [
                for (final a in g.agents)
                  ListTile(
                    leading: Text(a.emoji, style: const TextStyle(fontSize: 24)),
                    title: Text(a.name),
                    subtitle: Text(a.desc),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ChatPage(agent: a)),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _key = TextEditingController();
  final _model = TextEditingController(text: kDefaultModel);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _key.text = p.getString('api_key') ?? '';
    _model.text = p.getString('model') ?? kDefaultModel;
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('api_key', _key.text.trim());
    await p.setString(
      'model',
      _model.text.trim().isEmpty ? kDefaultModel : _model.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Saved')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _key,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Gemini API key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _model,
              decoration: const InputDecoration(
                labelText: 'Model name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _save, child: const Text('Save')),
            ),
            const SizedBox(height: 12),
            const Text(
              'Key is stored only on this phone.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _Msg {
  final String text;
  final bool mine;
  _Msg(this.text, this.mine);
}

class ChatPage extends StatefulWidget {
  final Agent agent;
  const ChatPage({super.key, required this.agent});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [];
  ChatSession? _chat;
  String _cfg = '';
  bool _busy = false;

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _busy) return;
    final p = await SharedPreferences.getInstance();
    final key = p.getString('api_key') ?? '';
    final modelName = p.getString('model') ?? kDefaultModel;
    if (key.isEmpty) {
      setState(() => _msgs.add(_Msg('Settings থেকে আগে API key দিন।', false)));
      return;
    }
    _ctrl.clear();
    setState(() {
      _msgs.add(_Msg(text, true));
      _busy = true;
    });
    _toBottom();
    try {
      final cfg = '$key|$modelName';
      if (_chat == null || _cfg != cfg) {
        final model = GenerativeModel(
          model: modelName,
          apiKey: key,
          systemInstruction: Content.system(widget.agent.prompt),
        );
        _chat = model.startChat();
        _cfg = cfg;
      }
      final res = await _chat!.sendMessage(Content.text(text));
      if (!mounted) return;
      setState(() => _msgs.add(_Msg(res.text ?? '(empty reply)', false)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _msgs.add(_Msg('Error: $e', false)));
    } finally {
      if (mounted) setState(() => _busy = false);
      _toBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.agent.emoji} ${widget.agent.name}')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(12),
                itemCount: _msgs.length,
                itemBuilder: (_, i) {
                  final m = _msgs[i];
                  return Align(
                    alignment:
                        m.mine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.88,
                      ),
                      decoration: BoxDecoration(
                        color: m.mine
                            ? cs.primaryContainer
                            : cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: SelectableText(m.text),
                    ),
                  );
                },
              ),
            ),
            if (_busy) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      minLines: 1,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: 'Message...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
