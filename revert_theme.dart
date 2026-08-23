import 'dart:io';

void main() {
  final dir = Directory('lib/widgets');
  for (var file in dir.listSync(recursive: true)) {
    if (file is File && file.path.endsWith('.dart')) {
      String content = file.readAsStringSync();
      
      content = content.replaceAll('Theme.of(context).colorScheme.onSurface.withOpacity(0.7)', 'AppTheme.textSecondary');
      content = content.replaceAll('Theme.of(context).colorScheme.onSurface', 'AppTheme.textPrimary');
      content = content.replaceAll('Theme.of(context).cardColor', 'AppTheme.cardColor');
      content = content.replaceAll('Theme.of(context).scaffoldBackgroundColor', 'AppTheme.background');
      
      file.writeAsStringSync(content);
      print('Reverted ${file.path}');
    }
  }
}
