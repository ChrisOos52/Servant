import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  const servantUrl = 'http://localhost:8080/api/watch';
  stdout.writeln('=== Five Two Continuous John Watchdog Active (Zero-delay while John works) ===');

  while (true) {
    try {
      final readScript = '''
tell application "Safari"
  if (count of windows) > 0 then
    set tabUrl to URL of current tab of front window
    if tabUrl starts with "https://app.kiro.dev" then
      do JavaScript "
        const isWorking = Array.from(document.querySelectorAll('button')).some(b => /stop|cancel/i.test(b.innerText || b.getAttribute('aria-label') || ''));
        isWorking ? document.body.innerText.slice(-4000) : 'IDLE';
      " in current tab of front window
    else
      return "IDLE"
    end if
  else
    return "IDLE"
  end if
end tell
''';
      final osa = await Process.run('osascript', ['-e', readScript]);
      final text = osa.stdout.toString().trim();
      if (text.isEmpty || text == 'IDLE') {
        await Future.delayed(const Duration(seconds: 2));
        continue;
      }

      final client = HttpClient();
      final req = await client.postUrl(Uri.parse(servantUrl));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({'text': text}));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      client.close();

      final verdict = (jsonDecode(body)['verdict'] ?? '').toString().trim();
      stdout.writeln('[${DateTime.now().toIso8601String().substring(11, 19)}] $verdict');

      if (verdict.toUpperCase().startsWith('STOP')) {
        final stopScript = '''
tell application "Safari"
  do JavaScript "
    const btns = Array.from(document.querySelectorAll('button'));
    const stopBtn = btns.find(b => /stop|cancel/i.test(b.innerText || b.getAttribute('aria-label') || ''));
    if (stopBtn) stopBtn.click();
  " in current tab of front window
end tell
display notification "$verdict" with title "Five Two Servant Paused John" sound name "Glass"
''';
        await Process.run('osascript', ['-e', stopScript]);
        await Future.delayed(const Duration(seconds: 3));
      }
    } catch (e) {
      await Future.delayed(const Duration(seconds: 3));
    }
  }
}
