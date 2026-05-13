import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/gemini_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _industryController = TextEditingController();
  final TextEditingController _keywordsController = TextEditingController();

  final GeminiService _geminiService = GeminiService();
  bool _isLoading = false;

  Future<void> _generateBrand() async {
    if (_nameController.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final newIdentity = await _geminiService.generateBrandIdentity(
        _nameController.text,
        _industryController.text,
        _keywordsController.text,
      );

      if (mounted) {
        Provider.of<ThemeProvider>(
          context,
          listen: false,
        ).updateIdentity(newIdentity);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _copyCode() {
    final identity = Provider.of<ThemeProvider>(
      context,
      listen: false,
    ).identity;
    final code =
        '''
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Color(0xFF${identity.primaryColor.replaceAll('#', '')}),
    primary: Color(0xFF${identity.primaryColor.replaceAll('#', '')}),
    secondary: Color(0xFF${identity.secondaryColor.replaceAll('#', '')}),
    background: Color(0xFF${identity.backgroundColor.replaceAll('#', '')}),
  ),
  textTheme: GoogleFonts.${identity.fontFamily.replaceAll(' ', '').toLowerCase()}TextTheme(),
  scaffoldBackgroundColor: Color(0xFF${identity.backgroundColor.replaceAll('#', '')}),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Color(0xFF${identity.primaryColor.replaceAll('#', '')}),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(${identity.borderRadius}),
      ),
    ),
  ),
)
''';
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Theme code copied to clipboard!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final identity = Provider.of<ThemeProvider>(context).identity;
    final theme = Theme.of(context);

    // Provide a default name if empty for visual purposes
    final displayBrandName = _nameController.text.isNotEmpty
        ? _nameController.text
        : 'Brand';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generative Brand AI'),
        backgroundColor: theme.colorScheme.primaryContainer,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop =
              constraints.maxWidth >
              800; // Check if we should place them side by side

          final controls = SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Brand Configuration',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Company Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _industryController,
                  decoration: const InputDecoration(labelText: 'Industry'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _keywordsController,
                  decoration: const InputDecoration(labelText: 'Keywords'),
                ),
                const SizedBox(height: 24),
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _generateBrand,
                        child: const Text(
                          'Generate Identity',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _copyCode,
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy Theme Code For Developers'),
                ),
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Properties Generated by AI:',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Font Family: ${identity.fontFamily}'),
                Text('Corners Radius: ${identity.borderRadius} px'),
                Text('Tagline: "${identity.tagline}"'),
              ],
            ),
          );

          final mockApp = Container(
            color:
                Colors.grey[200], // Neutral background to wrap the phone visual
            alignment: Alignment.center,
            padding: const EdgeInsets.all(24.0),
            child: AspectRatio(
              aspectRatio: 9 / 19, // Phone aspect ratio
              child: Container(
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: Colors.black87,
                    width: 6,
                  ), // Looks like a phone bezel
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 20),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Scaffold(
                  backgroundColor: theme.scaffoldBackgroundColor,
                  appBar: AppBar(
                    title: Text(
                      displayBrandName,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    centerTitle: true,
                    elevation: 0,
                  ),
                  body: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        identity.tagline,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 48),
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Email Address',
                          prefixIcon: const Icon(Icons.email),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Sign In',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Enable Face ID',
                            style: TextStyle(fontSize: 16),
                          ),
                          Switch(
                            value: true,
                            onChanged: (v) {},
                            activeThumbColor: theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                  floatingActionButton: FloatingActionButton(
                    onPressed: () {},
                    backgroundColor: theme.colorScheme.secondary,
                    child: Icon(
                      Icons.chat,
                      color: theme.colorScheme.onSecondary,
                    ),
                  ),
                  bottomNavigationBar: BottomNavigationBar(
                    selectedItemColor: theme.colorScheme.primary,
                    items: const [
                      BottomNavigationBarItem(
                        icon: Icon(Icons.home),
                        label: 'Home',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.person),
                        label: 'Profile',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          if (isDesktop) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: controls),
                const VerticalDivider(width: 1),
                Expanded(flex: 5, child: mockApp),
              ],
            );
          } else {
            return SingleChildScrollView(
              child: Column(
                children: [
                  controls,
                  const Divider(height: 1),
                  SizedBox(
                    height: 700,
                    child: mockApp,
                  ), // Set a fixed height for mobile view testing
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
