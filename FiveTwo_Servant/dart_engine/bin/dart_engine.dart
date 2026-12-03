import 'dart:convert';
import 'dart:io';
import 'dart:math';

Future<void> main() async {
  final home = Platform.environment['HOME']!;
  final baseDir = Directory('$home/FiveTwo_Servant');
  final helperPath = '${baseDir.path}/bin/macos_helper';
  final sessionsDir = Directory('${baseDir.path}/sessions');
  final archiveDir = Directory('${baseDir.path}/sessions/archive');
  final uploadsDir = Directory('${baseDir.path}/uploads');
  final studyDocsDir = Directory('$home/Documents/Servant_Exports');
  final threadPdfsDir = Directory('$home/Documents/Servant_Threads');

  for (final d in [
    sessionsDir,
    archiveDir,
    uploadsDir,
    studyDocsDir,
    threadPdfsDir,
    Directory('${baseDir.path}/spiritual_lens'),
    Directory('${baseDir.path}/law'),
    Directory('${baseDir.path}/five_two_wealth'),
    Directory('${baseDir.path}/learning/raw'),
    Directory('${baseDir.path}/learning/notes'),
    Directory('${baseDir.path}/john'),
  ]) {
    if (!d.existsSync()) d.createSync(recursive: true);
  }

  List<String> loadProhibitedTerms() {
    final file = File('${baseDir.path}/law/prohibited_terms.txt');
    if (!file.existsSync()) return [];
    return file
        .readAsLinesSync()
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty && !e.startsWith('#'))
        .toList();
  }

  Future<String> extractTextFromFile(String filePath) async {
    final lower = filePath.toLowerCase();
    if (lower.endsWith('.pdf')) {
      final res = await Process.run(helperPath, ['pdf2txt', filePath]);
      return res.stdout.toString().trim();
    } else if (lower.endsWith('.m4a') ||
        lower.endsWith('.mp3') ||
        lower.endsWith('.wav') ||
        lower.endsWith('.mp4') ||
        lower.endsWith('.mov')) {
      final res = await Process.run(helperPath, ['media2txt', filePath]);
      if (res.exitCode != 0) return '[Media transcription warning: ${res.stderr}]';
      return res.stdout.toString().trim();
    } else if (lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.webp')) {
      return '[Image attached: ${File(filePath).uri.pathSegments.last}]';
    } else {
      try {
        return File(filePath).readAsStringSync().trim();
      } catch (_) {
        return '';
      }
    }
  }

  Future<void> syncFolderTexts() async {
    for (final folder in ['spiritual_lens', 'law', 'five_two_wealth', 'learning/raw', 'john']) {
      final dir = Directory('${baseDir.path}/$folder');
      if (!dir.existsSync()) return;
      for (final entity in dir.listSync()) {
        if (entity is File) {
          final lower = entity.path.toLowerCase();
          if (lower.endsWith('.pdf') ||
              lower.endsWith('.m4a') ||
              lower.endsWith('.mp3') ||
              lower.endsWith('.wav') ||
              lower.endsWith('.mp4') ||
              lower.endsWith('.mov')) {
            final cacheTxt = File('${entity.path}.extracted.txt');
            if (!cacheTxt.existsSync() ||
                entity.lastModifiedSync().isAfter(cacheTxt.lastModifiedSync())) {
              final extracted = await extractTextFromFile(entity.path);
              if (extracted.isNotEmpty) {
                cacheTxt.writeAsStringSync(extracted);
              }
            }
          }
        }
      }
    }
  }

  // Returns a trimmed version of a file, capped at maxChars, keeping full sentences.
  String _readTrimmed(String path, {int maxChars = 800}) {
    final f = File(path);
    if (!f.existsSync()) return '';
    final raw = f.readAsStringSync().trim();
    if (raw.length <= maxChars) return raw;
    // Cut at last sentence boundary within limit
    final cut = raw.substring(0, maxChars);
    final lastStop = cut.lastIndexOf(RegExp(r'[.!?\n]'));
    return (lastStop > 200 ? cut.substring(0, lastStop + 1) : cut) + '\n[...trimmed]';
  }

  String loadAlwaysOnCore({String intentQuery = ''}) {
    final q = intentQuery.toLowerCase();
    final isWrite = RegExp(r'\b(email|draft|letter|reword|shorten|tone|reply|message)\b').hasMatch(q);
    final isCode = RegExp(r'\b(bash|code|dart|swift|john|wealthadvisor|audit|fix|file|script|git|repo|ui|html)\b').hasMatch(q);
    final isFsp = RegExp(r'\b(fsp|fsca|compliance|client|mandate|investment|wealth|financial|audit)\b').hasMatch(q);
    final isLaw = RegExp(r'\b(law|prohibit|banned|forbidden|rule|guideline|chri[s]|profile|workflow)\b').hasMatch(q);

    final buf = StringBuffer();

    // === ALWAYS ON: compact identity (never skip) ===
    buf.writeln('=== IDENTITY (HIGHEST PRIORITY) ===');
    buf.writeln('You are Five Two Servant, running 100% locally on Chris\'s M4 MacBook Air in South Africa via IBM Granite. Jesus Christ is Lord. Never suggest Python, VS Code, Homebrew, or Node.');

    // Spiritual lens: always load primary_purpose, load principles only for relevant queries
    final lensDir = Directory('${baseDir.path}/spiritual_lens');
    if (lensDir.existsSync()) {
      buf.writeln('=== SPIRITUAL LENS ===');
      final purposeFile = File('${lensDir.path}/primary_purpose.txt');
      if (purposeFile.existsSync()) buf.writeln(_readTrimmed(purposeFile.path, maxChars: 600));
      // Only load learned_principles for non-trivial queries
      if (q.length > 10) {
        final principlesFile = File('${lensDir.path}/learned_principles.txt');
        if (principlesFile.existsSync()) buf.writeln(_readTrimmed(principlesFile.path, maxChars: 400));
      }
    }

    // === CONDITIONAL: law files only when relevant ===
    buf.writeln('=== PROHIBITED TERMS (ALWAYS) ===');
    buf.writeln('Never output or suggest: Python, Kiro, Magic, Fairy, Demon, Daemon, or any occult/pagan term.');

    if (isLaw || isCode) {
      final lawDir = Directory('${baseDir.path}/law');
      if (lawDir.existsSync()) {
        buf.writeln('=== FULL LAW & GUIDELINES ===');
        for (final f in lawDir.listSync().whereType<File>()) {
          if (!isCode && f.path.endsWith('terminal_builder_protocol.txt')) continue;
          if (f.path.endsWith('.txt') || f.path.endsWith('.md')) {
            buf.writeln(_readTrimmed(f.path, maxChars: 600));
          }
        }
      }
    }

    // === CONDITIONAL: FSP / wealth context ===
    if (isFsp) {
      final wDir = Directory('${baseDir.path}/five_two_wealth');
      if (wDir.existsSync()) {
        buf.writeln('=== FIVE TWO INVESTMENTS (FSP 55875) ===');
        for (final f in wDir.listSync().whereType<File>()) {
          if (f.path.endsWith('.txt') || f.path.endsWith('.md')) {
            buf.writeln(_readTrimmed(f.path, maxChars: 800));
          }
        }
      }
    }

    // === MODE HINTS ===
    if (isCode) {
      buf.writeln('=== LIVE SELF-INSPECTION ===');
      buf.writeln('Before proposing any file edit, reply ONLY with: INSPECT: <single read-only command>');
    } else if (isWrite) {
      buf.writeln('Write calmly, respectfully, and directly. Clean prose only.');
    }

    return buf.toString();
  }

  String retrieveRelevantParagraphs(String query, {int topK = 3}) {
    final searchFolders = ['spiritual_lens', 'five_two_wealth', 'learning/notes', 'learning/raw', 'john'];
    final queryTokens = query
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2)
        .toSet();

    final scored = <Map<String, dynamic>>[];

    for (final folder in searchFolders) {
      final dir = Directory('${baseDir.path}/$folder');
      if (!dir.existsSync()) continue;
      for (final entity in dir.listSync(recursive: true).whereType<File>()) {
        if (!(entity.path.endsWith('.txt') || entity.path.endsWith('.md'))) continue;
        final raw = entity.readAsStringSync();
        final paragraphs = raw.split(RegExp(r'\n\s*\n'));
        for (final p in paragraphs) {
          final clean = p.trim();
          if (clean.length < 30) continue;
          final lower = clean.toLowerCase();
          double score = 0;
          if (folder == 'five_two_wealth') score += 0.5;
          for (final tok in queryTokens) {
            if (lower.contains(tok)) score += 1.0;
          }
          if (score > 0 || queryTokens.isEmpty) {
            scored.add({
              'score': score,
              'source': '$folder/${entity.uri.pathSegments.last}',
              'text': clean.length > 700 ? clean.substring(0, 700) : clean,
            });
          }
        }
      }
    }

    scored.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));
    final picked = scored.take(topK).toList();
    if (picked.isEmpty) return '';

    final buf = StringBuffer('=== RETRIEVED KNOWLEDGE PARAGRAPHS ===\n');
    for (final item in picked) {
      buf.writeln('[Source: ${item['source']}]');
      buf.writeln(item['text']);
      buf.writeln();
    }
    return buf.toString();
  }

  String scanProhibitedTermsInCodebase() {
    final prohibFile = File('${baseDir.path}/law/prohibited_terms.txt');
    if (!prohibFile.existsSync()) return 'No prohibited_terms.txt found.';
    final rawLines = prohibFile.readAsLinesSync();
    final terms = <String>{};
    for (final line in rawLines) {
      var clean = line.trim();
      if (clean.isEmpty || clean.startsWith('#')) continue;
      clean = clean.replaceFirst(RegExp(r'^\d+\.\s*'), '');
      clean = clean.replaceAll(RegExp(r'\([^)]*\)'), '');
      clean = clean.replaceAll('"', '').trim();
      if (clean.isEmpty) continue;
      terms.add(clean);
      for (final part in clean.split(RegExp(r'[/,]|\band\b'))) {
        final sub = part.trim();
        if (sub.length >= 3) terms.add(sub);
      }
    }
    if (terms.isEmpty) return 'No active prohibited terms configured.';

    final escaped = terms.map((t) => RegExp.escape(t)).toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final pattern = RegExp('\\b(${escaped.join('|')})\\b', caseSensitive: false);

    final scanDirs = ['dart_engine/bin', 'dart_engine/lib', 'bin', 'john'];
    final hits = <String>[];
    for (final relDir in scanDirs) {
      final dir = Directory('${baseDir.path}/$relDir');
      if (!dir.existsSync()) continue;
      for (final f in dir.listSync(recursive: true).whereType<File>()) {
        final name = f.uri.pathSegments.last;
        if (name == 'john_guardrails.md') continue;
        if (!(name.endsWith('.dart') || name.endsWith('.swift') || name.endsWith('.html') || name.endsWith('.md') || name.endsWith('.txt'))) continue;
        final lines = f.readAsLinesSync();
        for (int i = 0; i < lines.length; i++) {
          final m = pattern.firstMatch(lines[i]);
          if (m != null) {
            final relPath = f.path.replaceFirst('${baseDir.path}/', '');
            final snippet = lines[i].trim();
            hits.add('$relPath:${i + 1} [matched "${m.group(0)}"]: ${snippet.length > 140 ? snippet.substring(0, 140) + '...' : snippet}');
          }
        }
      }
    }
    if (hits.isEmpty) {
      return 'VERIFIED WHOLE-WORD CODEBASE SCAN (excluding law/, spiritual_lens/, learning/, and john_guardrails.md): 0 prohibited term matches found across all code and project docs.';
    }
    return 'VERIFIED WHOLE-WORD CODEBASE SCAN (${hits.length} exact matches found, excluding law/, spiritual_lens/, learning/, and john_guardrails.md):\n${hits.take(60).join('\n')}';
  }

  bool watchBaselineSet = false;
  Map<String, int> watchBaselineCounts = {};
  Map<String, DateTime> watchWordCooldown = {};
  Map<String, dynamic> lastMetrics = {};
  String lastWatchOcr = "";
  final List<String> recentReplies = [];
  static const int _loopWindowSize = 4;
  static const double _loopSimilarityThreshold = 0.85;
  // Smart routing: pick model based on message complexity and task type
  String _pickModel(String text, List<Map<String, dynamic>> history) {
    final q = text.toLowerCase();
    final wordCount = text.split(RegExp(r'\s+')).length;
    // Document/RAG tasks → command-r7b (best for reading and citing documents)
    final isDocTask = RegExp(r'\b(document|pdf|read|summarise|summarize|extract|table|invoice|contract|mandate|disclosure|fica|upload|attachment|from the file|from the doc)\b').hasMatch(q);
    if (isDocTask) return 'command-r7b';
    // Complex/long/code/FSP → granite3.3:8b
    final needsFullModel = wordCount > 30 ||
        RegExp(r'\b(code|dart|swift|script|fix|audit|compliance|fsp|fsca|mandate|investment|law|rule|explain|analyse|analyze|compare|why|how does|draft|letter|email|rewrite)\b').hasMatch(q) ||
        history.length > 6;
    return needsFullModel ? 'granite3.3:8b' : 'granite3.3:2b';
  }

  void _log(String msg) {
    final logFile = File('${baseDir.path}/servant_debug.log');
    logFile.writeAsStringSync('${DateTime.now().toIso8601String()} $msg\n', mode: FileMode.append);
  }

  Future<String> askGranite(List<Map<String, String>> messages, {int? maxTokens, String? forceModel}) async {
    final modelToUse = forceModel ?? 'granite3.3:8b';
    _log('[DEBUG askGranite] Starting with model=$modelToUse, messageCount=${messages.length}');
    final sw = Stopwatch()..start();
    final client = HttpClient();
    try {
      _log('[DEBUG askGranite] Creating HTTP request to Ollama...');
      final req = await client.postUrl(Uri.parse('http://localhost:11434/api/chat'));
      req.headers.contentType = ContentType.json;
      final payload = jsonEncode({
        'model': modelToUse,
        'keep_alive': -1,
        'options': {'num_ctx': 32768, 'temperature': 0.2, 'repeat_penalty': 1.1, if (maxTokens != null) 'num_predict': maxTokens},
        'messages': messages,
        'stream': false,
      });
      _log('[DEBUG askGranite] Payload size: ${payload.length} bytes, sending to Ollama...');
      req.write(payload);
      _log('[DEBUG askGranite] Waiting for Ollama response...');
      final res = await req.close();
      _log('[DEBUG askGranite] Got HTTP response, statusCode=${res.statusCode}');
      final body = await res.transform(utf8.decoder).join();
      _log('[DEBUG askGranite] Response body size: ${body.length} bytes');
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      sw.stop();
      final pTok = (decoded['prompt_eval_count'] ?? 0) as int;
      final rTok = (decoded['eval_count'] ?? 0) as int;
      final secs = (sw.elapsedMilliseconds / 1000.0).toStringAsFixed(2);
      final pct = (((pTok + rTok) / 32768.0) * 100).toStringAsFixed(1);
      lastMetrics = {
        'seconds': secs,
        'promptTokens': pTok,
        'replyTokens': rTok,
        'totalTokens': pTok + rTok,
        'ctxPercent': pct,
        'model': modelToUse,
      };
      final reply = (decoded['message']?['content'] ?? '').toString().trim();
      _log('[DEBUG askGranite] Reply length: ${reply.length} chars, tokens: prompt=$pTok reply=$rTok');
      // Track recent replies for loop detection
      recentReplies.add(reply);
      if (recentReplies.length > _loopWindowSize) recentReplies.removeAt(0);
      return reply;
    } catch (e) {
      _log('[DEBUG askGranite] EXCEPTION: $e');
      return 'Connection error (ensure Ollama is running): $e';
    } finally {
      client.close();
    }
  }

  Future<String> askGraniteWithInspect(List<Map<String, String>> messages, {String? forceModel}) async {
    _log('[DEBUG askGraniteWithInspect] Called with forceModel=$forceModel, messageCount=${messages.length}');
    var reply = await askGranite(messages, forceModel: forceModel);
    _log('[DEBUG askGraniteWithInspect] Got reply from askGranite, length=${reply.length}');
    for (int hop = 0; hop < 2; hop++) {
      final lines = reply.split(String.fromCharCode(10));
      String rawLine = "";
      for (final l in lines) {
        final t = l.trim();
        if (t.startsWith("INSPECT:")) {
          rawLine = t.substring(8).trim();
          break;
        }
      }
      if (rawLine.isEmpty) break;
      var cmd = rawLine.replaceAll("`", "").split("|").first.split(" (").first.trim();
      final allowed = ["ls", "cat", "sed", "grep", "head", "tail", "find", "git status", "git diff", "git log", "git branch", "~/FiveTwo_Servant/dart-sdk/bin/dart analyze"];
      final ok = allowed.any((p) => cmd == p || cmd.startsWith(p + " "));
      if (!ok || cmd.contains(";") || cmd.contains("&&") || cmd.contains(">") || cmd.contains(String.fromCharCode(36) + "(")) break;
      final res = await Process.run('/bin/zsh', ['-c', cmd]);
      final out = (res.stdout.toString() + res.stderr.toString()).trim();
      messages.add({'role': 'assistant', 'content': reply});
      messages.add({'role': 'user', 'content': 'INSPECT OUTPUT:\n${out.isEmpty ? "(empty)" : (out.length > 4000 ? out.substring(0, 4000) : out)}\nNow give Chris the verified answer.'});
      reply = await askGranite(messages, forceModel: forceModel);
    }
    return reply;
  }

  Map<String, dynamic> currentTaskStatus = {'active': false, 'label': '', 'current': 0, 'total': 0, 'percent': 0, 'etaSeconds': 0};

  Future<String> rewriteBookDocument(String fileName, String fullText, String instruction) async {
    final chunks = <String>[];
    const chunkSize = 4000;
    for (int i = 0; i < fullText.length; i += chunkSize) {
      chunks.add(fullText.substring(i, min(i + chunkSize, fullText.length)));
    }
    final rewritten = StringBuffer();
    final caff = await Process.start('/usr/bin/caffeinate', ['-i']);
    final watch = Stopwatch()..start();
    try {
      for (int i = 0; i < chunks.length; i++) {
        final pct = chunks.isEmpty ? 0 : ((i / chunks.length) * 100).round();
        final avgMs = i > 0 ? (watch.elapsedMilliseconds / i) : 8000;
        final etaSec = (((chunks.length - i) * avgMs) / 1000).round();
        currentTaskStatus = {'active': true, 'label': 'Rewriting $fileName', 'current': i + 1, 'total': chunks.length, 'percent': pct, 'etaSeconds': etaSec};
        final sectionOut = await askGranite([
          {'role': 'system', 'content': loadAlwaysOnCore()},
          {
            'role': 'user',
            'content': 'Rewrite Section ${i + 1} of ${chunks.length} of "$fileName" strictly through the lens of Spiritual Lens and Law. Preserve 100% of Chris\'s core message, facts, and meaning; adjust tone and clarity only. Additional direction: $instruction\n\nText:\n${chunks[i]}'
          }
        ]);
        rewritten.writeln(sectionOut);
        rewritten.writeln();
      }
      currentTaskStatus = {'active': true, 'label': 'Exporting Apple Pages manuscript...', 'current': chunks.length, 'total': chunks.length, 'percent': 99, 'etaSeconds': 5};
      final safeBase = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final tmpTxt = File('${uploadsDir.path}/${safeBase}_rewritten.txt');
      tmpTxt.writeAsStringSync(rewritten.toString());
      final pagesOutPath = '${studyDocsDir.path}/${safeBase}_Rewritten.pages';
      await Process.run(helperPath, ['txt2pages', tmpTxt.path, pagesOutPath]);
      if (tmpTxt.existsSync()) tmpTxt.deleteSync();
      return pagesOutPath;
    } finally {
      caff.kill();
      currentTaskStatus = {'active': false, 'label': '', 'current': 0, 'total': 0, 'percent': 100, 'etaSeconds': 0};
    }
  }

  Future<Map<String, String>> studyLearningDocument(String fileName, String fullText, {bool extractProhibited = false}) async {
    if (fullText.trim().isEmpty) {
      return {'pagesPath': '', 'addedLens': 'ERROR: No readable text found in "$fileName".'};
    }
    final chunks = <String>[];
    const chunkSize = 6000;
    for (int i = 0; i < fullText.length; i += chunkSize) {
      chunks.add(fullText.substring(i, min(i + chunkSize, fullText.length)));
    }

    final detailedNotes = StringBuffer();
    detailedNotes.writeln('STUDY NOTES: $fileName');
    detailedNotes.writeln('Studied on: ${DateTime.now().toIso8601String()} (SAST)');
    detailedNotes.writeln('=' * 50);
    detailedNotes.writeln();

    final caff = await Process.start('/usr/bin/caffeinate', ['-i']);
    final watch = Stopwatch()..start();
    try {
      for (int i = 0; i < chunks.length; i++) {
        final pct = ((i / chunks.length) * 100).round();
        final avgMs = i > 0 ? (watch.elapsedMilliseconds / i) : 8000;
        final etaSec = (((chunks.length - i) * avgMs) / 1000).round();
        currentTaskStatus = {'active': true, 'label': 'Studying $fileName', 'current': i + 1, 'total': chunks.length, 'percent': pct, 'etaSeconds': etaSec};
        final studyPrompt = [
          {
            'role': 'system',
            'content': loadAlwaysOnCore(),
          },
          {
            'role': 'user',
            'content':
                'Study Section ${i + 1} of ${chunks.length} from "$fileName". Write thorough, detailed study notes (NOT brief bullets). Organize strictly under two headings:\n1. CORE PRINCIPLES\n2. HOW THIS APPLIES TO OUR WORK\n\nContent:\n${chunks[i]}'
          }
        ];
        final sectionNote = await askGranite(studyPrompt);
        detailedNotes.writeln('--- Section ${i + 1} ---');
        detailedNotes.writeln(sectionNote);
        detailedNotes.writeln();
      }
      currentTaskStatus = {'active': true, 'label': 'Updating Spiritual Lens & exporting Pages...', 'current': chunks.length, 'total': chunks.length, 'percent': 99, 'etaSeconds': 5};

    final safeBase = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final noteTxtFile = File('${baseDir.path}/learning/notes/$safeBase.notes.txt');
    noteTxtFile.writeAsStringSync(detailedNotes.toString());

    // Distill into Spiritual Lens
    final lensDistill = await askGranite([
      {'role': 'system', 'content': loadAlwaysOnCore()},
      {
        'role': 'user',
        'content':
            'Extract the permanent core values, spiritual standards, and character rules from these study notes so they become part of Servant\'s permanent Spiritual Lens:\n\n${detailedNotes.toString().substring(0, min(8000, detailedNotes.length))}'
      }
    ]);
    final learnedLensFile = File('${baseDir.path}/spiritual_lens/learned_principles.txt');
    learnedLensFile.writeAsStringSync(
      '\n\n--- Learned from $fileName ---\n$lensDistill',
      mode: FileMode.append,
    );

    final pagesOutPath = '${studyDocsDir.path}/${safeBase}_Study_Notes.pages';
    await Process.run(helperPath, ['txt2pages', noteTxtFile.path, pagesOutPath]);
    String addedProhib = '';
    if (extractProhibited) {
      addedProhib = await askGranite([
        {'role': 'system', 'content': loadAlwaysOnCore()},
        {'role': 'user', 'content': 'List ONLY the specific words, phrases, and defiling concepts that must be prohibited and avoided based on these study notes (one per line, concise):\n\n${detailedNotes.toString().substring(0, min(8000, detailedNotes.length))}'}
      ]);
      File('${baseDir.path}/law/prohibited_terms.txt').writeAsStringSync('\n# Added from $fileName\n$addedProhib\n', mode: FileMode.append);
      final addedRules = await askGranite([
        {'role': 'system', 'content': loadAlwaysOnCore()},
        {'role': 'user', 'content': 'Distill ONLY the actionable operational and behavioral rules from these study notes into concise bullet points for Servant\'s permanent Law:\n\n${detailedNotes.toString().substring(0, min(8000, detailedNotes.length))}'}
      ]);
      File('${baseDir.path}/law/learned_rules.txt').writeAsStringSync('\n# Added from $fileName\n$addedRules\n', mode: FileMode.append);
    }
    return {'pagesPath': pagesOutPath, 'addedLens': lensDistill, 'addedProhib': addedProhib};
    } finally {
      caff.kill();
      currentTaskStatus = {'active': false, 'label': '', 'current': 0, 'total': 0, 'percent': 100, 'etaSeconds': 0};
    }
  }

  File sessionFile(String id, {bool archived = false}) {
    final safeId = id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    final name = '${safeId.isEmpty ? "default" : safeId}.json';
    final sub = archived ? '${sessionsDir.path}/archive' : sessionsDir.path;
    Directory(sub).createSync(recursive: true);
    return File('$sub/$name');
  }
  Map<String, dynamic> loadSession(String id) {
    var f = sessionFile(id);
    if (!f.existsSync()) f = sessionFile(id, archived: true);
    if (!f.existsSync()) return {'id': id, 'title': 'New Thread', 'updatedAt': DateTime.now().toIso8601String(), 'summary': '', 'messages': <Map<String, dynamic>>[]};
    return jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  }
  void saveSession(Map<String, dynamic> session) {
    session['updatedAt'] = DateTime.now().toIso8601String();
    final isArch = session['archived'] == true || (!sessionFile(session['id'].toString()).existsSync() && sessionFile(session['id'].toString(), archived: true).existsSync());
    sessionFile(session['id'].toString(), archived: isArch).writeAsStringSync(const JsonEncoder.withIndent(' ').convert(session));
  }
  List<Map<String, dynamic>> listSessions({bool archivedOnly = false}) {
    final dir = Directory(archivedOnly ? '${sessionsDir.path}/archive' : sessionsDir.path);
    if (!dir.existsSync()) return [];
    final list = <Map<String, dynamic>>[];
    for (final f in dir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.json')) continue;
      try {
        final d = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
        list.add({'id': d['id'], 'title': d['title'] ?? d['id'], 'updatedAt': d['updatedAt'] ?? '', 'count': (d['messages'] as List?)?.length ?? 0});
      } catch (_) {}
    }
    list.sort((a, b) => b['updatedAt'].toString().compareTo(a['updatedAt'].toString()));
    return list;
  }
Future syncGitAudit() async {
final auditDir = Directory('$home/WealthAdvisor_Audit');
if (!auditDir.existsSync()) return 'Audit repo not found.';
final res = await Process.run('git', ['-C', auditDir.path, 'fetch', '--all']);
if (res.exitCode != 0) return 'Git fetch warning: ${res.stderr}';
final log = await Process.run('git', ['-C', auditDir.path, 'log', '--all', '-n', '5', '--oneline']);
return 'GitHub synced. Latest commits:\n${log.stdout}'.trim();
}
String scanFolder(String targetPath) {
final dir = Directory(targetPath.replaceFirst('~', home));
if (!dir.existsSync()) return 'Folder not found: $targetPath';
final banned = loadProhibitedTerms();
final hits = [];
for (final entity in dir.listSync(recursive: true)) {
if (entity is File && !entity.path.contains('/.git/')) {
final name = entity.path.toLowerCase();
if (name.endsWith('.py')) {
hits.add('BANNED FILE TYPE: ${entity.path}');
continue;
}
try {
final lines = entity.readAsLinesSync();
lines.asMap().forEach((idx, line) {
final lower = line.toLowerCase();
for (final term in banned) {
if (RegExp(r'\b' + RegExp.escape(term) + r'\b').hasMatch(lower)) {
hits.add('${entity.path} (line ${idx + 1}): matched "$term"');
}
}
});
} catch (_) {}
}
}
return hits.isEmpty
? 'PASS: 0 prohibited terms or files found in $targetPath.'
: 'VIOLATIONS FOUND (${hits.length}):\n${hits.join('\n')}';
}
await syncFolderTexts();
final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
stdout.writeln('=== FiveTwo Servant Engine v2 Running on Port 8080 ===');
server.listen((HttpRequest req) async {
req.response.headers.set('Cache-Control', 'no-store, no-cache, must-revalidate, max-age=0');
req.response.headers.set('Pragma', 'no-cache');
if (req.method == 'GET' && req.uri.path == '/') {
req.response.headers.contentType = ContentType.html;
req.response.write(File('${baseDir.path}/dart_engine/bin/index.html').readAsStringSync());
await req.response.close();
return;
}
if (req.method == 'GET' && req.uri.path == '/api/sessions') {
req.response.headers.contentType = ContentType.json;
req.response.write(jsonEncode({'sessions': listSessions(archivedOnly: req.uri.queryParameters['archived'] == '1')}));
await req.response.close();
return;
}
if (req.method == 'POST' && req.uri.path == '/api/session/load') {
final data = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
final session = loadSession((data['id'] ?? 'default').toString());
req.response.headers.contentType = ContentType.json;
req.response.write(jsonEncode(session));
await req.response.close();
return;
}
if (req.method == 'POST' && req.uri.path == '/api/session/rename') {
  final data = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
  final sid = (data['id'] ?? 'default').toString();
  final s = loadSession(sid);
  s['title'] = (data['title'] ?? 'New Thread').toString().trim();
  saveSession(s);
  req.response.headers.contentType = ContentType.json;
  req.response.write(jsonEncode({'ok': true}));
  await req.response.close();
  return;
}
if (req.method == 'POST' && req.uri.path == '/api/session/unarchive') {
  final data = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
  final sid = (data['id'] ?? '').toString();
  final archF = File('${baseDir.path}/sessions/archive/$sid.json');
  if (archF.existsSync()) {
    final s = jsonDecode(archF.readAsStringSync()) as Map<String, dynamic>;
    s['archived'] = false;
    File('${baseDir.path}/sessions/$sid.json').writeAsStringSync(jsonEncode(s));
    archF.deleteSync();
  }
  req.response.headers.contentType = ContentType.json;
  req.response.write(jsonEncode({'ok': true}));
  await req.response.close();
  return;
}
if (req.method == 'POST' && req.uri.path == '/api/session/archive') {
      final data = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
      final id = (data['id'] ?? 'default').toString();
      final src = sessionFile(id);
      if (src.existsSync()) {
        final sess = jsonDecode(src.readAsStringSync()) as Map<String, dynamic>;
        sess['archived'] = true;
        sessionFile(id, archived: true).writeAsStringSync(const JsonEncoder.withIndent(' ').convert(sess));
        src.deleteSync();
      }
      req.response.headers.contentType = ContentType.json;
      req.response.write(jsonEncode({'ok': true}));
      await req.response.close();
      return;
    }
if (req.method == 'POST' && req.uri.path == '/api/session/purge') {
final data = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
final id = (data['id'] ?? '').toString();
for (final f in [sessionFile(id), sessionFile(id, archived: true)]) { if (f.existsSync()) f.deleteSync(); }
req.response.headers.contentType = ContentType.json;
req.response.write(jsonEncode({'ok': true}));
await req.response.close();
return;
}
if (req.method == 'POST' && req.uri.path == '/api/session/pdf') {
final data = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
final id = (data['id'] ?? 'default').toString();
final session = loadSession(id);
final title = (session['title'] ?? id).toString();
final msgs = (session['messages'] as List).cast<Map<String, dynamic>>();
final buf = StringBuffer();
buf.writeln('FIVE TWO SERVANT — THREAD TRANSCRIPT');
buf.writeln('Thread: $title');
buf.writeln('Exported: ${DateTime.now().toIso8601String()} (SAST)');
buf.writeln('=' * 55);
buf.writeln();
if ((session['summary'] ?? '').toString().isNotEmpty) {
buf.writeln('[Archived Context Summary]\n${session['summary']}\n');
}
for (final m in msgs) {
final who = m['role'] == 'user' ? 'CHRIS' : 'SERVANT';
buf.writeln('$who:\n${m['content']}\n');
buf.writeln('-' * 40);
}
final tmpTxt = File('${uploadsDir.path}/export_$id.txt');
tmpTxt.writeAsStringSync(buf.toString());
final safeTitle = title.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
final pdfOut = '${threadPdfsDir.path}/${safeTitle}${DateTime.now().millisecondsSinceEpoch}.pdf';
await Process.run(helperPath, ['txt2pdf', tmpTxt.path, pdfOut]);
if (tmpTxt.existsSync()) tmpTxt.deleteSync();
req.response.headers.contentType = ContentType.json;
req.response.write(jsonEncode({'ok': true, 'path': pdfOut}));
await req.response.close();
return;
}
if (req.method == 'POST' && req.uri.path == '/api/upload') {
final data = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
final fileName = (data['fileName'] ?? 'attachment.bin').toString();
final b64 = (data['base64'] ?? '').toString();
final bytes = base64Decode(b64);
final savedFile = File('${uploadsDir.path}/${DateTime.now().millisecondsSinceEpoch}_$fileName');
savedFile.writeAsBytesSync(bytes);
final extracted = await extractTextFromFile(savedFile.path);
req.response.headers.contentType = ContentType.json;
req.response.write(jsonEncode({
'ok': true,
'savedPath': savedFile.path,
'fileName': fileName,
'extractedText': extracted,
}));
await req.response.close();
return;
}
if (req.method == 'POST' && req.uri.path == '/api/watch') {
String screenText = '';
bool isBaseline = false;
bool disableWatch = false;
if (req.contentLength > 0) {
  try {
    final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
    screenText = (body['text'] ?? '').toString().trim();
    isBaseline = body['baseline'] == true;
    disableWatch = body['disable'] == true;
  } catch (_) {}
}

// Check for temporary disable file
final disableFile = File('${baseDir.path}/.watch_disabled');
if (disableFile.existsSync() || disableWatch) {
  req.response.headers.contentType = ContentType.json;
  req.response.write(jsonEncode({'verdict': 'DISABLED'}));
  await req.response.close();
  return;
}

if (screenText.isEmpty) {
  final safariRead = await Process.run('osascript', [
    '-e',
    'tell application "Safari"\nrepeat with w in windows\nrepeat with t in tabs of w\nif (URL of t starts with "https://app.kiro.dev") then\nreturn do JavaScript "(document.body.innerText + \' \' + Array.from(document.querySelectorAll(\'textarea,input,[contenteditable=true]\')).map(e=>e.value||e.innerText||\'\').join(\' \')).slice(-6000)" in t\nend if\nend repeat\nend repeat\nend tell'
  ]);
  screenText = safariRead.stdout.toString().trim();
}
req.response.headers.contentType = ContentType.json;
if (screenText.isEmpty || (!isBaseline && screenText == lastWatchOcr)) {
  req.response.write(jsonEncode({'verdict': 'UNCHANGED'}));
  await req.response.close();
  return;
}
lastWatchOcr = screenText;

final currentCounts = <String, int>{};
String newProhibWord = '';
final prohibFile = File('${baseDir.path}/law/prohibited_terms.txt');
if (prohibFile.existsSync()) {
  final terms = <String>{};
  for (final line in prohibFile.readAsLinesSync()) {
    var clean = line.trim();
    if (clean.isEmpty || clean.startsWith('#')) continue;
    clean = clean.replaceFirst(RegExp(r'^\d+\.\s*'), '').replaceAll(RegExp(r'\([^)]*\)'), '').replaceAll('"', '').trim();
    if (clean.isEmpty) continue;
    terms.add(clean);
    for (final part in clean.split(RegExp(r'[/,]|\band\b'))) {
      final sub = part.trim();
      if (sub.length >= 3) terms.add(sub);
    }
  }
  if (terms.isNotEmpty) {
    final scrubbedScreen = screenText
        .replaceAll(RegExp(r'WATCH ALERT >.*', caseSensitive: false), '');
    // Split into words, check each word EXACTLY matches a prohibited term
    final words = scrubbedScreen.split(RegExp(r'\s+'));
    final matchedWords = <String, String>{}; // matched word -> original term
    
    for (final word in words) {
      // Remove only leading/trailing punctuation, keep the word intact
      final cleanWord = word.replaceAll(RegExp(r'^[^\w]+|[^\w]+$'), '').toLowerCase();
      if (cleanWord.isEmpty) continue;
      
      // Only match if the ENTIRE cleaned word exactly equals a prohibited term
      for (final term in terms) {
        if (cleanWord == term.toLowerCase()) {
          matchedWords[cleanWord] = word;
          currentCounts[term.toLowerCase()] = (currentCounts[term.toLowerCase()] ?? 0) + 1;
          break; // Found match, move to next word
        }
      }
    }
    
    // Check for new words
    for (final entry in matchedWords.entries) {
      final key = entry.key;
      final originalWord = entry.value;
      if (!isBaseline && newProhibWord.isEmpty) {
        final wasInBaseline = watchBaselineCounts.containsKey(key);
        if (!wasInBaseline) {
          // Find context in original screen text
          final idx = scrubbedScreen.toLowerCase().indexOf(originalWord.toLowerCase());
          if (idx >= 0) {
            final start = idx > 30 ? idx - 30 : 0;
            final end = idx + originalWord.length + 30 < scrubbedScreen.length ? idx + originalWord.length + 30 : scrubbedScreen.length;
            final matchContext = scrubbedScreen.substring(start, end).replaceAll('\n', ' ').trim();
            newProhibWord = '$originalWord (found in: "$matchContext")';
          } else {
            newProhibWord = originalWord;
          }
          break;
        }
      }
    }
  }
}

if (isBaseline || !watchBaselineSet) {
  watchBaselineSet = true;
  watchBaselineCounts = currentCounts;
  req.response.write(jsonEncode({'verdict': 'BASELINE_SET', 'acknowledged': watchBaselineCounts}));
  await req.response.close();
  return;
}

String verdict = newProhibWord.isNotEmpty
    ? 'STOP: New prohibited term "$newProhibWord" detected on John\'s screen!'
    : 'OK';

// Loop detection: check if recent replies are suspiciously similar
if (verdict == 'OK' && recentReplies.length >= _loopWindowSize) {
  int loopMatches = 0;
  final base = recentReplies.last;
  final baseWords = base.toLowerCase().split(RegExp(r'\s+')).toSet();
  for (int i = 0; i < recentReplies.length - 1; i++) {
    final otherWords = recentReplies[i].toLowerCase().split(RegExp(r'\s+')).toSet();
    if (baseWords.isEmpty || otherWords.isEmpty) continue;
    final intersection = baseWords.intersection(otherWords).length;
    final union = baseWords.union(otherWords).length;
    final similarity = union > 0 ? intersection / union : 0.0;
    if (similarity >= _loopSimilarityThreshold) loopMatches++;
  }
  if (loopMatches >= _loopWindowSize - 1) {
    verdict = 'STOP: John appears to be looping — ${_loopWindowSize} similar replies in a row detected.';
  }
}

if (verdict.toUpperCase().startsWith('STOP')) {
  watchBaselineCounts = currentCounts;
  final wordKey = newProhibWord.isNotEmpty ? newProhibWord.toLowerCase() : '__loop__';
  final until = watchWordCooldown[wordKey];
  if (until != null && DateTime.now().isBefore(until)) {
    verdict = 'OK';
  } else {
    watchWordCooldown[wordKey] = DateTime.now().add(const Duration(seconds: 15));
    // Click Stop button on app.kiro.dev in Safari/Chrome browser
    final clickScript = '''
tell application "Safari"
  repeat with w in windows
    repeat with t in tabs of w
      set tabUrl to ""
      try
        set tabUrl to (URL of t as text)
      end try
      if (tabUrl starts with "https://app.kiro.dev") or (tabUrl starts with "http://app.kiro.dev") then
        set current tab of w to t
        set index of w to 1
        activate
        delay 0.3
        try
          do JavaScript "
            const stopBtn = Array.from(document.querySelectorAll('button')).find(b => 
              (b.innerText && b.innerText.toLowerCase().includes('stop')) || 
              (b.getAttribute('aria-label') && b.getAttribute('aria-label').toLowerCase().includes('stop'))
            );
            if (stopBtn) { 
              stopBtn.click(); 
              'CLICKED_STOP';
            } else {
              'NO_STOP_BUTTON_FOUND';
            }
          " in t
        end try
        return "STOP_ATTEMPTED"
      end if
    end repeat
  end repeat
  return "NO_KIRO_TAB"
end tell
''';
    final clickRes = await Process.run('osascript', ['-e', clickScript]);
    stderr.writeln('[WatchClick] out=${clickRes.stdout.toString().trim()} err=${clickRes.stderr.toString().trim()}');
    // Also send Mac notification with sound
    final notifyScript = 'display notification "${verdict.replaceAll('"', "'")}" with title "Five Two Servant — Watch Alert" sound name "Glass"';
    await Process.run('osascript', ['-e', notifyScript]);
  }
}
req.response.write(jsonEncode({'verdict': verdict}));
await req.response.close();
return;
}
if (req.method == 'POST' && req.uri.path == '/api/action') {
      print('[DEBUG] /api/action endpoint HIT');
      currentTaskStatus = {'active': true, 'label': 'Processing request...', 'current': 1, 'total': 1, 'percent': 1, 'etaSeconds': 0};
final data = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
print('[DEBUG] Received data: mode=${data['mode']}, text length=${(data['text'] ?? '').toString().length}');
final mode = (data['mode'] ?? 'chat').toString();
final text = (data['text'] ?? '').toString().trim();
final sessionId = (data['sessionId'] ?? 'default').toString();
var attachmentPath = (data['attachmentPath'] ?? '').toString();
var attachmentName = (data['attachmentName'] ?? '').toString();
var attachmentText = (data['attachmentText'] ?? '').toString();
final session = loadSession(sessionId);
final msgs = (session['messages'] as List).cast<Map<String, dynamic>>();
String reply = '';
if (mode == 'reload') {
await syncFolderTexts();
reply = 'All folders (Spiritual Lens, Law, Five Two Wealth, Learning, John) synced and indexed.';
} else if (mode == 'john_send') {
  final inbox = File('${baseDir.path}/john/inbox.txt');
  final stamp = DateTime.now().toIso8601String();
  inbox.writeAsStringSync('\n--- Directive from Chris & Servant ($stamp) ---\n$text\n', mode: FileMode.append);
  reply = 'Directive delivered to John (~/FiveTwo_Servant/john/inbox.txt):\n"$text"';
} else if (mode == 'audit') {
final gitStatus = await syncGitAudit();
final target = text.isEmpty ? '$home/WealthAdvisor_Audit' : text;
final scanReport = scanFolder(target);
reply = '$gitStatus\n\n$scanReport';
} else if (mode == 'lesson') {
final dist = await askGranite([{'role': 'system', 'content': 'Distill Chris\'s correction or rule into 1-2 permanent, crystal-clear bullet points for Servant\'s Law:'}, {'role': 'user', 'content': text}]);
File('${baseDir.path}/law/learned_rules.txt').writeAsStringSync('\n$dist\n', mode: FileMode.append);
reply = 'Saved permanent lesson to Law (law/learned_rules.txt):\n$dist';
} else if (mode == 'tone') {
reply = await askGranite([
{'role': 'system', 'content': 'You are a communication editor. Rewrite the user\'s draft so it sounds calm, respectful, warm, and professional without sounding attacking or defensive. Keep 100% of the core facts and request intact. Output ONLY the rewritten message—no commentary, no bash commands, no bullet lists.'},
{'role': 'user', 'content': text},
]);
} else {
final lower = text.toLowerCase();
final pathMatch = RegExp(r'(learning/raw/[\w\-. /]+\.txt)', caseSensitive: false).firstMatch(text);
if (attachmentPath.isEmpty && pathMatch != null) {
  final candidate = File('${baseDir.path}/${pathMatch.group(1)!.trim()}');
  if (candidate.existsSync()) {
    attachmentPath = candidate.path;
    attachmentName = candidate.uri.pathSegments.last;
    attachmentText = candidate.readAsStringSync();
  }
}
// Check if Chris wants the attached file filed into a permanent folder
if (attachmentPath.isNotEmpty && File(attachmentPath).existsSync()) {
final srcFile = File(attachmentPath);
if (lower.contains('rewrite')) {
            final pagesPath = await rewriteBookDocument(attachmentName, attachmentText, text);
            reply = 'Rewrote "$attachmentName" through Spiritual Lens (100% message preserved) and exported your Apple Pages manuscript here:\nfile://$pagesPath';
          } else if (lower.contains('learning')) {
final dest = File('${baseDir.path}/learning/raw/$attachmentName');
if (srcFile.path != dest.path) srcFile.copySync(dest.path);
File('${dest.path}.extracted.txt').writeAsStringSync(attachmentText);
final studyOut = await studyLearningDocument(attachmentName, attachmentText, extractProhibited: true);
reply = 'Saved "$attachmentName" to Learning, studied all sections in depth, updated Spiritual Lens, and exported your Apple Pages study notes:\nfile://${studyOut['pagesPath']}\n\n=== SUMMARY OF SPIRITUAL PRINCIPLES ADDED ===\n${studyOut['addedLens']}${(studyOut['addedProhib'] ?? '').isNotEmpty ? '\n\n=== PROHIBITED TERMS & CONCEPTS ADDED ===\n${studyOut['addedProhib']}' : ''}';
          } else if (lower.contains('spiritual')) {
            final dest = File('${baseDir.path}/spiritual_lens/$attachmentName');
            if (srcFile.path != dest.path) srcFile.copySync(dest.path);
            File('${dest.path}.extracted.txt').writeAsStringSync(attachmentText);
            reply = 'Saved "$attachmentName" directly into Spiritual Lens as a permanent core foundation.';
} else if (lower.contains('law')) {
final dest = File('${baseDir.path}/law/$attachmentName');
if (srcFile.path != dest.path) srcFile.copySync(dest.path);
File('${baseDir.path}/law/law.txt').writeAsStringSync(
'\n\n--- Added from $attachmentName ---\n$attachmentText',
mode: FileMode.append,
);
reply = 'Added "$attachmentName" to Law (law/law.txt) as a permanent mandatory rule.';
} else if (lower.contains('five two wealth') || lower.contains('wealth') || lower.contains('fsp')) {
final dest = File('${baseDir.path}/five_two_wealth/$attachmentName');
if (srcFile.path != dest.path) srcFile.copySync(dest.path);
File('${dest.path}.extracted.txt').writeAsStringSync(attachmentText);
reply = 'Added "$attachmentName" to Five Two Wealth regulatory rules.';
}
}
if (reply.isEmpty) {
final wantsProhibScan = (lower.contains('prohibit') || lower.contains('these words') || lower.contains('feature in the system') || lower.contains('exact location')) && (lower.contains('where') || lower.contains('list') || lower.contains('find') || lower.contains('location') || lower.contains('scan') || lower.contains('feature'));
if (wantsProhibScan) {
  reply = scanProhibitedTermsInCodebase();
}
}
if (reply.isEmpty) {
final userTurnContent = attachmentText.isNotEmpty
? '$text\n\n[Attached File: $attachmentName]\n${attachmentText.substring(0, min(3500, attachmentText.length))}'
: text;
if (lower.contains('train yourself') || lower.contains('remember this') || lower.contains('put everything i') || lower.contains('save to your memory')) {
  final distilled = await askGranite([{'role': 'system', 'content': 'Extract ONLY permanent rules, preferences, or facts Chris wants remembered forever as concise bullet points:'}, {'role': 'user', 'content': text}]);
  File('${baseDir.path}/law/learned_rules.txt').writeAsStringSync('\n- $distilled', mode: FileMode.append);
}
if (msgs.isEmpty && text.isNotEmpty && (session['title'] == null || session['title'] == 'New Thread')) {
session['title'] = text.length > 120 ? "${text.substring(0, 120)}..." : text;
}
msgs.add({'role': 'user', 'content': text.isNotEmpty ? text : '[Attached: $attachmentName]'});
// Auto-compress if thread gets very long (> 24 messages)
if (msgs.length > 24) {
final older = msgs.sublist(0, msgs.length - 12);
final dump = older.map((m) => '${m['role']}: ${m['content']}').join('\n');
final sum = await askGranite([
{'role': 'system', 'content': 'Compress this earlier conversation into key facts, figures, and decisions:'},
{'role': 'user', 'content': dump.substring(0, min(10000, dump.length))}
]);
session['summary'] = '${session['summary']}\n$sum'.trim();
msgs.removeRange(0, msgs.length - 12);
}
final ragContext = retrieveRelevantParagraphs(userTurnContent);
final sysPrompt = StringBuffer(loadAlwaysOnCore(intentQuery: userTurnContent));
if (ragContext.isNotEmpty) sysPrompt.writeln(ragContext);
if ((session['summary'] ?? '').toString().isNotEmpty) {
sysPrompt.writeln('=== EARLIER THREAD SUMMARY ===\n${session['summary']}\n');
}

// Web search before building model messages
String webContext = '';
final wantsWeb = RegExp(r'\b(search|look up|find online|check online|check the internet|search online|google|what is the latest|current price|news|today)\b').hasMatch(lower);
if (wantsWeb) {
  final searchQuery = Uri.encodeComponent(text.replaceAll(RegExp(r'\b(search|look up|find online|check the internet|search online|google for|please)\b', caseSensitive: false), '').trim());
  try {
    final searchClient = HttpClient();
    final searchReq = await searchClient.getUrl(Uri.parse('https://api.duckduckgo.com/?q=$searchQuery&format=json&no_html=1&skip_disambig=1'));
    searchReq.headers.set('User-Agent', 'FiveTwoServant/1.0');
    final searchRes = await searchReq.close().timeout(const Duration(seconds: 8));
    final searchBody = await searchRes.transform(utf8.decoder).join();
    searchClient.close();
    final searchData = jsonDecode(searchBody) as Map<String, dynamic>;
    final abstract = (searchData['AbstractText'] ?? '').toString().trim();
    final relatedTopics = (searchData['RelatedTopics'] as List? ?? [])
        .take(3)
        .map((t) => (t as Map?)?['Text']?.toString() ?? '')
        .where((s) => s.isNotEmpty)
        .join('\n');
    if (abstract.isNotEmpty || relatedTopics.isNotEmpty) {
      webContext = '=== WEB SEARCH RESULTS ===\n${abstract.isNotEmpty ? abstract : ''}\n${relatedTopics.isNotEmpty ? relatedTopics : ''}'.trim();
    }
  } catch (_) {
    webContext = '=== WEB SEARCH ===\nCould not reach the internet. Answering from local knowledge only.';
  }
}
if (webContext.isNotEmpty) sysPrompt.writeln(webContext);

final modelMessages = <Map<String, String>>[
{'role': 'system', 'content': sysPrompt.toString()},
];
for (int i = 0; i < msgs.length - 1; i++) {
modelMessages.add({
'role': msgs[i]['role'].toString(),
'content': msgs[i]['content'].toString(),
});
}
if (lower.contains('train yourself') || lower.contains('remember this') || lower.contains('save to your memory')) {
  final dist = await askGranite([{'role': 'system', 'content': 'Extract ONLY permanent rules or facts Chris wants remembered forever as short bullets:'}, {'role': 'user', 'content': text}]);
  File('${baseDir.path}/law/learned_rules.txt').writeAsStringSync('\n- $dist', mode: FileMode.append);
}

// Smart model routing
final chosenModel = _pickModel(userTurnContent, msgs);
_log('[DEBUG /api/action] Chose model: $chosenModel for text: "${userTurnContent.substring(0, min(100, userTurnContent.length))}"');
modelMessages.add({'role': 'system', 'content': 'RULES: Answer directly from your Spiritual Lens, Law, and retrieved ~/FiveTwo_Servant/john/ docs. Never suggest Homebrew or Python. If Chris asks about or wants to edit a local Mac file/folder and you have not seen its exact contents yet, output ONLY: INSPECT: <single read-only command> (no markdown fences). Model in use: $chosenModel.'});
modelMessages.add({'role': 'user', 'content': userTurnContent});
_log('[DEBUG /api/action] About to call askGraniteWithInspect with ${modelMessages.length} messages');
reply = await askGraniteWithInspect(modelMessages, forceModel: chosenModel);
_log('[DEBUG /api/action] askGraniteWithInspect returned, reply length: ${reply.length}');
msgs.add({'role': 'assistant', 'content': reply});
session['messages'] = msgs;
saveSession(session);
} else {
msgs.add({'role': 'user', 'content': '$text [File: $attachmentName]'});
msgs.add({'role': 'assistant', 'content': reply});
session['messages'] = msgs;
saveSession(session);
}
}
req.response.headers.contentType = ContentType.json;
currentTaskStatus = {'active': false, 'label': '', 'current': 0, 'total': 0, 'percent': 100, 'etaSeconds': 0};
print('[DEBUG] Sending response: reply length=${reply.length}, metrics=$lastMetrics');
      req.response.write(jsonEncode({'reply': reply, 'session': session, 'metrics': lastMetrics}));
await req.response.close();
return;
}
if (req.method == 'GET' && req.uri.path == '/api/status') {
      req.response.headers.contentType = ContentType.json;
      req.response.write(jsonEncode(currentTaskStatus));
      await req.response.close();
      return;
    }
    if (req.method == 'GET' && req.uri.path == '/api/test') {
      req.response.headers.contentType = ContentType.json;
      // Direct test of Ollama
      final testClient = HttpClient();
      try {
        final testReq = await testClient.postUrl(Uri.parse('http://localhost:11434/api/chat'));
        testReq.headers.contentType = ContentType.json;
        testReq.write(jsonEncode({
          'model': 'granite3.3:2b',
          'messages': [{'role': 'user', 'content': 'What is 2+2?'}],
          'stream': false,
        }));
        final testRes = await testReq.close();
        final testBody = await testRes.transform(utf8.decoder).join();
        req.response.write(jsonEncode({'test': 'success', 'ollama_response': testBody}));
      } catch (e) {
        req.response.write(jsonEncode({'test': 'failed', 'error': e.toString()}));
      } finally {
        testClient.close();
      }
      await req.response.close();
      return;
    }
    req.response.statusCode = HttpStatus.notFound;
    await req.response.close();
  });
}
