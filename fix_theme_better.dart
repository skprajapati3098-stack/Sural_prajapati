import 'dart:io';

void main() {
  final dir = Directory('lib/widgets');
  for (var file in dir.listSync(recursive: true)) {
    if (file is File && file.path.endsWith('.dart')) {
      String content = file.readAsStringSync();
      
      content = content.replaceAll(', color: AppTheme.textSecondary', '');
      content = content.replaceAll('color: AppTheme.textSecondary, ', '');
      content = content.replaceAll('color: AppTheme.textSecondary,', '');
      content = content.replaceAll('color: AppTheme.textSecondary', '');
      
      content = content.replaceAll(', color: AppTheme.textPrimary', '');
      content = content.replaceAll('color: AppTheme.textPrimary, ', '');
      content = content.replaceAll('color: AppTheme.textPrimary,', '');
      content = content.replaceAll('color: AppTheme.textPrimary', '');
      
      file.writeAsStringSync(content);
      print('Fixed ${file.path}');
    }
  }
}
