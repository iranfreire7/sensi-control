import 'package:flutter/material.dart';

void main() => runApp(const SensiControlApp());

const bg = Color(0xFF090710);
const panel = Color(0xFF171322);
const purple = Color(0xFF985BFF);
const pink = Color(0xFFFF3D9A);

class SensiControlApp extends StatelessWidget {
  const SensiControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sensi Control',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
          surface: panel,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [purple, pink]),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(Icons.gamepad_rounded, size: 27),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SENSI CONTROL',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        )),
                    Text('CONTROLE SEU ESTILO DE JOGO',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 9,
                          letterSpacing: 1,
                        )),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: 'Configurações',
                ),
              ],
            ),
            const SizedBox(height: 34),
            const Text('SEU PAINEL',
                style: TextStyle(
                  color: pink,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontSize: 11,
                )),
            const SizedBox(height: 8),
            const Text('Prepare sua\nconfiguração.',
                style: TextStyle(
                  fontSize: 32,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                )),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF30204B), Color(0xFF171322)],
                ),
                border: Border.all(color: purple.withValues(alpha: .45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.sports_esports, color: pink, size: 20),
                      SizedBox(width: 8),
                      Text('JOGO SELECIONADO',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.bold,
                          )),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('Free Fire',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 4),
                  const Text('Free Fire normal • Android',
                      style: TextStyle(color: Colors.white60)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Text('com.dts.freefireth',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white70,
                        )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('FERRAMENTAS',
                style: TextStyle(
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  fontSize: 11,
                )),
            const SizedBox(height: 12),
            const ToolTile(
              icon: Icons.tune_rounded,
              title: 'Sensibilidade X / Y',
              subtitle: 'Controles independentes e perfis',
              tag: 'PRÓXIMA ETAPA',
            ),
            const SizedBox(height: 10),
            const ToolTile(
              icon: Icons.palette_outlined,
              title: 'Ajustes visuais',
              subtitle: 'Nitidez, cor, contraste e brilho',
              tag: 'EM DESENVOLVIMENTO',
            ),
            const SizedBox(height: 22),
            const Center(
              child: Text(
                'SENSI CONTROL  •  VERSÃO 1.0',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ToolTile extends StatelessWidget {
  const ToolTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tag,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String tag;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: purple.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: pink),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                    )),
                const SizedBox(height: 7),
                Text(tag,
                    style: const TextStyle(
                      color: purple,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: .8,
                    )),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white38),
        ],
      ),
    );
  }
}
