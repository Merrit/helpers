import 'package:helpers/helpers.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'launch_url.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color.fromRGBO(0, 179, 255, 1),

        /// Fallback font family needed to display emojis in color.
        fontFamilyFallback: const ['Noto Color Emoji'],
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  void _onDestinationSelected(int index) {
    setState(() {
      this.index = index;

      switch (index) {
        case 1:
          body = const _ReleaseNotesExample();
          break;
        default:
          body = home;
      }
    });
  }

  static const Widget home = Center(
    child: SizedBox(
      width: 300,
      height: 300,
      child: Text('Demonstrate and test helper package features'),
    ),
  );

  Widget body = home;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final width = mediaQuery.size.width;
    final bool isSmall = width < 600;

    const List<NavigationRailDestination> destinations = [
      NavigationRailDestination(
        label: Text('Home'),
        icon: Icon(Icons.home),
      ),
      NavigationRailDestination(
        label: Text('Release Notes'),
        icon: Icon(Icons.notes),
      ),
    ];

    // No navigation from 0 to 600 dp screen width, then a NavigationRail with
    // just icons, then an extended NavigationRail with both icons and labels.
    return Scaffold(
      body: Row(
        children: [
          if (!isSmall) ...[
            NavigationRail(
              extended: width >= 840,
              destinations: destinations,
              onDestinationSelected: _onDestinationSelected,
              selectedIndex: index,
            ),
            const VerticalDivider(width: 1),
          ],
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _ReleaseNotesExample extends StatelessWidget {
  const _ReleaseNotesExample();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const Text('Release Notes'),
          ElevatedButton(
            onPressed: () => _showReleaseNotes(context),
            child: const Text('Show Release Notes'),
          ),
        ],
      ),
    );
  }

  Future<void> _showReleaseNotes(BuildContext context) async {
    final releaseNotesService = ReleaseNotesService(
      client: http.Client(),
      repository: 'merrit/nyrna',
    );

    final releaseNotes = await releaseNotesService.getReleaseNotes('v2.17.0');
    if (releaseNotes == null) return;

    // ignore until fixed:https://github.com/dart-lang/linter/issues/4007
    // ignore: use_build_context_synchronously
    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return ReleaseNotesDialog(
          releaseNotes: releaseNotes,
          showDonateButton: true,
          donateCallback: () {},
          launchURL: (url) => launchURL(url),
          onClose: () => Navigator.of(context).pop(),
        );
      },
    );
  }
}
