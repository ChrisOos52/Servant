import 'dart:io';

Future<void> main() async {
  final home = Platform.environment['HOME']!;
  final baseDir = Directory('$home/FiveTwo_Servant');
  
  stdout.writeln('=== Five Two Independent Watchdog Active (Monitors Kiro 24/7) ===');
  
  // Load prohibited terms once at startup
  List<String> loadProhibitedTerms() {
    final file = File('${baseDir.path}/law/prohibited_terms.txt');
    if (!file.existsSync()) return [];
    return file
        .readAsLinesSync()
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty && !e.startsWith('#'))
        .map((e) {
          // Clean up numbered list format
          e = e.replaceFirst(RegExp(r'^\d+\.\s*'), '');
          e = e.replaceAll(RegExp(r'\([^)]*\)'), '');
          e = e.replaceAll('"', '').trim();
          return e;
        })
        .where((e) => e.isNotEmpty)
        .toList();
  }
  
  final prohibited = loadProhibitedTerms();
  if (prohibited.isEmpty) {
    stderr.writeln('ERROR: No prohibited terms loaded!');
    exit(1);
  }
  
  stdout.writeln('Watching for ${prohibited.length} prohibited terms...');
  
  String lastScreenText = '';
  Map<String, DateTime> cooldowns = {};
  
  while (true) {
    try {
      // Read Safari screen - look for Kiro tab
      final readScript = '''
tell application "Safari"
  repeat with w in windows
    repeat with t in tabs of w
      set tabUrl to ""
      try
        set tabUrl to (URL of t as text)
      end try
      if (tabUrl starts with "https://app.kiro.dev") or (tabUrl starts with "http://app.kiro.dev") then
        try
          return do JavaScript "document.body.innerText.slice(-8000)" in t
        end try
      end if
    end repeat
  end repeat
  return "NO_KIRO_TAB"
end tell
''';
      
      final readResult = await Process.run('osascript', ['-e', readScript]);
      final screenText = readResult.stdout.toString().trim();
      
      if (screenText.isEmpty || screenText == 'NO_KIRO_TAB') {
        await Future.delayed(const Duration(seconds: 2));
        continue;
      }
      
      if (screenText == lastScreenText) {
        await Future.delayed(const Duration(milliseconds: 500));
        continue;
      }
      
      lastScreenText = screenText;
      final lowerScreen = screenText.toLowerCase();
      
      // Check for prohibited terms
      String? foundTerm;
      for (final term in prohibited) {
        if (term.length < 3) continue;
        final pattern = RegExp(r'\b' + RegExp.escape(term) + r'\b', caseSensitive: false);
        if (pattern.hasMatch(lowerScreen)) {
          foundTerm = term;
          break;
        }
      }
      
      if (foundTerm != null) {
        // Check cooldown
        final cooldownKey = foundTerm.toLowerCase();
        final cooldownUntil = cooldowns[cooldownKey];
        if (cooldownUntil != null && DateTime.now().isBefore(cooldownUntil)) {
          await Future.delayed(const Duration(milliseconds: 500));
          continue;
        }
        
        // Set cooldown for 10 seconds
        cooldowns[cooldownKey] = DateTime.now().add(const Duration(seconds: 10));
        
        stdout.writeln('[${DateTime.now().toIso8601String().substring(11, 19)}] STOP: Detected "$foundTerm"');
        
        // Click Stop button in Safari on Kiro page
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
        delay 0.2
        try
          do JavaScript "
            const stopBtn = Array.from(document.querySelectorAll('button')).find(b => {
              const text = (b.innerText || b.getAttribute('aria-label') || '').toLowerCase();
              return text.includes('stop') || text.includes('cancel');
            });
            if (stopBtn) {
              stopBtn.click();
              'CLICKED';
            } else {
              'NO_BUTTON';
            }
          " in t
        end try
        return "ATTEMPTED"
      end if
    end repeat
  end repeat
  return "NO_TAB"
end tell
''';
        
        final clickResult = await Process.run('osascript', ['-e', clickScript]);
        stdout.writeln('[Click] ${clickResult.stdout.toString().trim()}');
        
        // Mac notification with sound
        final notifyScript = 'display notification "Detected: $foundTerm" with title "🛑 Five Two Servant — STOPPED JOHN" sound name "Glass"';
        await Process.run('osascript', ['-e', notifyScript]);
        
        await Future.delayed(const Duration(seconds: 2));
      } else {
        await Future.delayed(const Duration(milliseconds: 500));
      }
      
    } catch (e) {
      stderr.writeln('[Error] $e');
      await Future.delayed(const Duration(seconds: 3));
    }
  }
}
