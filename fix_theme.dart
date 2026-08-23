import 'dart:io';

void main() {
  final dir = Directory('lib/widgets');
  for (var file in dir.listSync(recursive: true)) {
    if (file is File && file.path.endsWith('.dart')) {
      String content = file.readAsStringSync();
      
      content = content.replaceAll('AppTheme.textSecondary', 'Theme.of(context).colorScheme.onSurface.withOpacity(0.7)');
      content = content.replaceAll('AppTheme.textPrimary', 'Theme.of(context).colorScheme.onSurface');
      content = content.replaceAll('AppTheme.cardColor', 'Theme.of(context).cardColor');
      content = content.replaceAll('AppTheme.background', 'Theme.of(context).scaffoldBackgroundColor');
      
      file.writeAsStringSync(content);
      print('Updated ${file.path}');
    }
  }
}
