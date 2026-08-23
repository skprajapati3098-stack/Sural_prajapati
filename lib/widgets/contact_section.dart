import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firebase_service.dart';
import '../models/portfolio_settings.dart';
import '../models/contact_message.dart';

class ContactSection extends StatefulWidget {
  const ContactSection({Key? key}) : super(key: key);

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSent = false;
  bool _isSending = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSending = true);
      
      try {
        final msg = ContactMessage(
          name: _nameController.text,
          email: _emailController.text,
          message: _messageController.text,
          timestamp: DateTime.now(),
        );
        
        await FirebaseService().sendMessage(msg);
        
        // Open WhatsApp
        final phone = "918787079679";
        final text = "Hi Suraj, I am ${_nameController.text}.\nEmail: ${_emailController.text}\n\n${_messageController.text}";
        final url = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(text)}");
        
        if (await canLaunchUrl(url)) {
          await launchUrl(url);
        }
        
        setState(() => _isSent = true);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      } finally {
        if (mounted) setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 800;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      color: AppTheme.cardColor.withOpacity(0.3),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Let's Connect",
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 60),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Contact Info
                  Expanded(
                    flex: isMobile ? 0 : 1,
                    child: isMobile ? const SizedBox() : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Get In Touch",
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "I'm always open to discussing new projects, creative ideas or opportunities to be part of your visions.",
                          style: TextStyle(fontSize: 16, color: AppTheme.accent),
                        ),
                        const SizedBox(height: 24),
                        StreamBuilder<PortfolioSettings>(
                          initialData: PortfolioSettings.fromMap({}),
                          stream: FirebaseService().getSettings(),
                          builder: (context, snapshot) {
                            final settings = snapshot.data ?? PortfolioSettings.fromMap({});
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (settings.email.isNotEmpty) _contactMethod(Icons.email, settings.email, url: 'mailto:${settings.email}'),
                                if (settings.mobile.isNotEmpty) _contactMethod(Icons.phone, settings.mobile, url: 'tel:${settings.mobile}'),
                                if (settings.linkedinUrl.isNotEmpty) _contactMethod(FontAwesomeIcons.linkedinIn, settings.linkedinUrl.replaceAll('https://www.', '').replaceAll('https://', ''), url: settings.linkedinUrl),
                                if (settings.youtubeUrl.isNotEmpty) _contactMethod(FontAwesomeIcons.youtube, settings.youtubeUrl.replaceAll('https://www.', '').replaceAll('https://', ''), url: settings.youtubeUrl),
                                if (settings.instagramUrl.isNotEmpty) _contactMethod(FontAwesomeIcons.instagram, settings.instagramUrl.replaceAll('https://www.instagram.com/', '@').replaceAll('https://instagram.com/', '@'), url: settings.instagramUrl),
                              ],
                            );
                          }
                        )
                      ],
                    ),
                  ),
                  if (!isMobile) const SizedBox(width: 40),
                  // Contact Form
                  Expanded(
                    flex: 1,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: _isSent 
                            ? Container(
                                height: 300,
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.check_circle, color: Colors.green, size: 60),
                                    const SizedBox(height: 16),
                                    const Text(
                                      "Thanks! Your message has been sent.",
                                      style: TextStyle(fontSize: 18),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              )
                            : Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    TextFormField(
                                      controller: _nameController,
                                      decoration: _inputDecoration("Name"),
                                      validator: (val) => val!.isEmpty ? "Enter name" : null,
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _emailController,
                                      decoration: _inputDecoration("Email"),
                                      validator: (val) => val!.isEmpty ? "Enter email" : null,
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _messageController,
                                      decoration: _inputDecoration("Message"),
                                      maxLines: 4,
                                      validator: (val) => val!.isEmpty ? "Enter message" : null,
                                    ),
                                    const SizedBox(height: 24),
                                    SizedBox(
                                      width: double.infinity,
                                      child: _isSending ? const Center(child: CircularProgressIndicator()) : ElevatedButton(
                                        onPressed: _sendMessage,
                                        child: const Text("Send Message & WhatsApp"),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                      ),
                    ),
                  )
                ],
              )
            ],
          ).animate().fade(duration: 500.ms).slideY(begin: 0.1),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.primary),
      ),
    );
  }

  Widget _contactMethod(IconData icon, String text, {String? url}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: url != null ? () async {
          String finalUrl = url;
          if (!finalUrl.startsWith('http') && !finalUrl.startsWith('mailto:') && !finalUrl.startsWith('tel:')) {
            finalUrl = 'https://$finalUrl';
          }
          final uri = Uri.parse(finalUrl);
          await launchUrl(uri);
        } : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.accent),
            const SizedBox(width: 16),
            Text(text, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
