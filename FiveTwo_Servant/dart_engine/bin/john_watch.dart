import 'dart:io';

Future<void> main() async {
  final home = Platform.environment['HOME']!;
  final baseDir = Directory('$home/FiveTwo_Servant');
  
  stdout.writeln('=== Five Two Independent Watchdog Active (Monitors Kiro 24/7) ===');
  
  // Load prohibited terms
  List<String> loadProhibitedTerms() {
    final file = File('${baseDir.path}/law/prohibited_terms.txt');
    if (!file.existsSync()) return [];
    return file
        .readAsLinesSync()
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty && !e.startsWith('#'))
        .map((e) {
          e = e.replaceFirst(RegExp(r'^\d+\.\s*'), '');
          e = e.replaceAll(RegExp(r'\([^)]*\)'), '');
          e = e.replaceAll('"', '').trim();
          return e;
        })
        .where((e) => e.isNotEmpty && e.length >= 3)
        .toList();
  }
  
  final prohibited = loadProhibitedTerms();
  if (prohibited.isEmpty) {
    stderr.writeln('ERROR: No prohibited terms loaded!');
    exit(1);
  }
  
  stdout.writeln('Watching for ${prohibited.length} prohibited terms...');
  stdout.writeln('Scanning every 500ms...');
  
  String lastScreenText = '';
  Map<String, DateTime> cooldowns = {};
  
  while (true) {
    try {
      // Read Safari screen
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
      
      // Always check for new violations, even if screen hasn't changed much
      final lowerScreen = screenText.toLowerCase();
      
      // Check for prohibited terms
      String? foundTerm;
      for (final term in prohibited) {
        final pattern = RegExp(r'\b' + RegExp.escape(term) + r'\b', caseSensitive: false);
        if (pattern.hasMatch(lowerScreen)) {
          foundTerm = term;
          break;
        }
      }
      
      if (foundTerm != null) {
        // Create unique key: term + context (50 chars before and after)
        final termIndex = lowerScreen.indexOf(foundTerm.toLowerCase());
        final start = termIndex > 50 ? termIndex - 50 : 0;
        final end = termIndex + foundTerm.length + 50;
        final context = lowerScreen.substring(start, end < lowerScreen.length ? end : lowerScreen.length);
        final uniqueKey = '${foundTerm}_${context.hashCode}';
        
        // Check cooldown using unique key
        final cooldownUntil = cooldowns[uniqueKey];
        if (cooldownUntil != null && DateTime.now().isBefore(cooldownUntil)) {
          await Future.delayed(const Duration(milliseconds: 500));
          continue;
        }
        
        // Set cooldown for 60 seconds on this specific occurrence
        cooldowns[uniqueKey] = DateTime.now().add(const Duration(seconds: 60));
        
        stdout.writeln('[${DateTime.now().toIso8601String().substring(11, 19)}] 🛑 STOP: Detected "$foundTerm"');
        
        // Click Stop button using the EXACT selector from Kiro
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
        delay 0.15
        try
          set clickResult to do JavaScript "
            // Find Stop button using exact class name
            let btn = document.querySelector('button[class*=_stopButton]');
            if (!btn) {
              // Fallback: search all buttons for 'Stop' text
              const allBtns = Array.from(document.querySelectorAll('button'));
              btn = allBtns.find(b => {
                const text = (b.innerText || b.textContent || '').trim().toLowerCase();
                return text === 'stop';
              });
            }
            if (btn) {
              btn.click();
              'CLICKED_STOP';
            } else {
              'NO_STOP_BUTTON_FOUND';
            }
          " in t
          return "Result: " & clickResult
        on error errMsg
          return "Error: " & errMsg
        end try
      end if
    end repeat
  end repeat
  return "NO_KIRO_TAB_FOUND"
end tell
''';
        
        final clickResult = await Process.run('osascript', ['-e', clickScript]);
        final clickOutput = clickResult.stdout.toString().trim();
        stdout.writeln('[Click] $clickOutput');
        
        if (clickResult.stderr.toString().isNotEmpty) {
          stderr.writeln('[ClickError] ${clickResult.stderr}');
        }
        
        // Mac notification
        final notifyScript = 'display notification "Prohibited term detected: $foundTerm\\n\\nAttempted to stop John." with title "🛑 Five Two Servant — STOPPED" sound name "Glass"';
        await Process.run('osascript', ['-e', notifyScript]);
        
        await Future.delayed(const Duration(seconds: 1));
      }
      
      lastScreenText = screenText;
      await Future.delayed(const Duration(milliseconds: 500));
      
    } catch (e) {
      stderr.writeln('[Error] $e');
      await Future.delayed(const Duration(seconds: 3));
    }
  }
}
