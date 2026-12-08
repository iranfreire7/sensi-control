import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

void main() => runApp(const SensiControlApp());

const bg = Color(0xFF090710);
const panel = Color(0xFF171322);
const purple = Color(0xFF985BFF);
const pink = Color(0xFFFF3D9A);

class SensiControlApp extends StatelessWidget {
  const SensiControlApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Sensi Control',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: bg,
          colorScheme: ColorScheme.fromSeed(
            seedColor: purple, brightness: Brightness.dark, surface: panel),
          sliderTheme: const SliderThemeData(
            activeTrackColor: pink,
            thumbColor: pink,
            inactiveTrackColor: Color(0xFF40364F),
          ),
          useMaterial3: true,
        ),
        home: const SensitivityPage(),
      );
}

class SensitivityPage extends StatefulWidget {
  const SensitivityPage({super.key});
  @override
  State<SensitivityPage> createState() => _SensitivityPageState();
}

class _SensitivityPageState extends State<SensitivityPage> with WidgetsBindingObserver {
  static const _displayChannel = MethodChannel('sensi_control/display');
  bool canWriteSettings = false;
  bool canDrawOverlays = false;
  bool overlayRunning = false;
  double x = 95, y = 85;
  double brightness = 50, contrast = 50, saturation = 50, sharpness = 50;
  String profile = 'Personalizado';
  bool loading = true;

  static const presets = <String, List<double>>{
    'Precisão': [75, 65],
    'Equilibrado': [95, 85],
    'Rápido': [125, 115],
    'Personalizado': [95, 85],
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    _refreshBrightnessPermission();
    _refreshOverlayPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshBrightnessPermission();
      _refreshOverlayPermission();
    }
  }

  Future<void> _refreshBrightnessPermission() async {
    try {
      final allowed = await _displayChannel.invokeMethod<bool>('hasWriteSettingsPermission') ?? false;
      if (mounted) setState(() => canWriteSettings = allowed);
    } on PlatformException {
      if (mounted) setState(() => canWriteSettings = false);
    }
  }

  Future<void> _refreshOverlayPermission() async {
    try {
      final allowed = await _displayChannel.invokeMethod<bool>('hasOverlayPermission') ?? false;
      if (mounted) setState(() => canDrawOverlays = allowed);
    } on PlatformException {
      if (mounted) setState(() => canDrawOverlays = false);
    }
  }

  Future<void> _requestOverlayPermission() async {
    try {
      await _displayChannel.invokeMethod<void>('requestOverlayPermission');
    } on PlatformException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível abrir a autorização: ${e.message ?? e.code}')),
      );
    }
  }

  Future<void> _toggleOverlay() async {
    if (!canDrawOverlays) { await _requestOverlayPermission(); return; }
    try {
      if (overlayRunning) {
        await _displayChannel.invokeMethod<void>('stopGameOverlay');
        if (mounted) setState(() => overlayRunning = false);
      } else {
        await _displayChannel.invokeMethod<void>('startGameOverlay', {
          'x': x.round(), 'y': y.round(), 'profile': profile,
        });
        if (mounted) setState(() => overlayRunning = true);
      }
    } on PlatformException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Falha no painel flutuante: ${e.message ?? e.code}')),
      );
    }
  }

  Future<void> _requestBrightnessPermission() async {
    try {
      await _displayChannel.invokeMethod<void>('requestWriteSettingsPermission');
    } on PlatformException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível abrir a autorização: ${e.message ?? e.code}')),
      );
    }
  }

  Future<void> _changeBrightness(double value) async {
    setState(() => brightness = value);
    if (!canWriteSettings) return;
    try {
      await _displayChannel.invokeMethod<void>('setSystemBrightness', {'value': (value * 255 / 100).round()});
    } on PlatformException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Falha ao aplicar brilho: ${e.message ?? e.code}')),
      );
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      x = prefs.getDouble('sensi_x') ?? 95;
      y = prefs.getDouble('sensi_y') ?? 85;
      brightness = prefs.getDouble('visual_brightness') ?? 50;
      contrast = prefs.getDouble('visual_contrast') ?? 50;
      saturation = prefs.getDouble('visual_saturation') ?? 50;
      sharpness = prefs.getDouble('visual_sharpness') ?? 50;
      profile = prefs.getString('sensi_profile') ?? 'Personalizado';
      if (!presets.containsKey(profile)) profile = 'Personalizado';
      loading = false;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('sensi_x', x);
    await prefs.setDouble('sensi_y', y);
    await prefs.setDouble('visual_brightness', brightness);
    await prefs.setDouble('visual_contrast', contrast);
    await prefs.setDouble('visual_saturation', saturation);
    await prefs.setDouble('visual_sharpness', sharpness);
    await prefs.setString('sensi_profile', profile);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuração salva neste dispositivo.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _selectProfile(String? value) async {
    if (value == null) return;
    final values = presets[value]!;
    setState(() {
      profile = value;
      x = values[0];
      y = values[1];
    });
    await _save();
  }

  Future<void> _reset() async {
    setState(() {
      profile = 'Personalizado';
      x = 95;
      y = 85;
    });
    await _save();
  }

  void _change({double? newX, double? newY}) {
    setState(() {
      if (newX != null) x = newX;
      if (newY != null) y = newY;
      profile = 'Personalizado';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator(color: pink))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                children: [
                  Row(children: [
                    Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [purple, pink]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.gamepad_rounded, size: 26),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SENSI CONTROL', style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w900,
                          letterSpacing: 1)),
                        Text('SEU AJUSTE. SEU CONTROLE.', style: TextStyle(
                          color: Colors.white54, fontSize: 9, letterSpacing: 1)),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Restaurar valores',
                      onPressed: _reset,
                      icon: const Icon(Icons.restart_alt_rounded),
                    ),
                  ]),
                  const SizedBox(height: 28),
                  const Text('SENSIBILIDADE', style: TextStyle(
                    color: pink, fontWeight: FontWeight.bold,
                    fontSize: 11, letterSpacing: 2)),
                  const SizedBox(height: 7),
                  const Text('Ajuste os eixos\nX e Y separadamente.',
                    style: TextStyle(fontSize: 29, height: 1.13,
                      fontWeight: FontWeight.w800)),
                  const SizedBox(height: 22),
                  _gameCard(),
                  const SizedBox(height: 14),
                  _overlayCard(),
                  const SizedBox(height: 18),
                  _profileCard(),
                  const SizedBox(height: 14),
                  _axisCard('Eixo X', 'Movimento horizontal', x,
                    Icons.swap_horiz_rounded,
                    (v) => _change(newX: v)),
                  const SizedBox(height: 12),
                  _axisCard('Eixo Y', 'Movimento vertical', y,
                    Icons.swap_vert_rounded,
                    (v) => _change(newY: v)),
                  const SizedBox(height: 18),
                  _visualCard(),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save_rounded),
                      label: const Text('SALVAR CONFIGURAÇÃO',
                        style: TextStyle(fontWeight: FontWeight.w800,
                          letterSpacing: .8)),
                      style: FilledButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF211A2D),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: purple.withValues(alpha: .3)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: pink, size: 19),
                        SizedBox(width: 10),
                        Expanded(child: Text(
                          'Os valores são sugestões salvas no Sensi Control. '
                          'O Android não permite que este app altere diretamente '
                          'a sensibilidade interna do Free Fire.',
                          style: TextStyle(color: Colors.white70,
                            height: 1.4, fontSize: 11))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Center(child: Text(
                    'SEM RECURSOS DE FPS • SENSI CONTROL',
                    style: TextStyle(color: Colors.white38,
                      fontSize: 9, letterSpacing: 1))),
                ],
              ),
      ),
    );
  }

  Widget _overlayCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: purple.withValues(alpha: .35))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [Icon(Icons.picture_in_picture_alt_rounded, color: pink),
        SizedBox(width: 9), Text('MODO DE JOGO', style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.1))]),
      const SizedBox(height: 7),
      Text(canDrawOverlays ? 'Permissão para aparecer sobre outros aplicativos ativada.'
        : 'Autorize o painel para aparecer por cima dos jogos.',
        style: const TextStyle(color: Colors.white70, fontSize: 11)),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: canDrawOverlays ? _toggleOverlay : _requestOverlayPermission,
        icon: Icon(overlayRunning ? Icons.stop_circle_outlined : Icons.open_in_new_rounded),
        label: Text(!canDrawOverlays ? 'AUTORIZAR SOBRE OUTROS APPS'
          : overlayRunning ? 'DESATIVAR PAINEL FLUTUANTE' : 'ATIVAR PAINEL FLUTUANTE'),
        style: FilledButton.styleFrom(backgroundColor:
          overlayRunning ? const Color(0xFF7A294B) : purple))),
      const SizedBox(height: 5),
      const Text('O painel mostra o perfil e os valores X/Y enquanto você usa outro app. Ele não injeta comandos nem altera a sensibilidade interna do jogo.',
        style: TextStyle(color: Colors.white54, fontSize: 10, height: 1.35)),
    ]),
  );

  Widget _gameCard() => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(21),
      gradient: const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF30204B), Color(0xFF171322)]),
      border: Border.all(color: purple.withValues(alpha: .4)),
    ),
    child: const Row(children: [
      Icon(Icons.sports_esports_rounded, color: pink, size: 28),
      SizedBox(width: 12),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('JOGO SELECIONADO', style: TextStyle(
            color: Colors.white54, fontSize: 9, letterSpacing: 1.3)),
          SizedBox(height: 3),
          Text('Free Fire', style: TextStyle(
            fontSize: 21, fontWeight: FontWeight.w800)),
          Text('Free Fire normal • Android',
            style: TextStyle(color: Colors.white60, fontSize: 11)),
        ],
      )),
      Icon(Icons.verified_rounded, color: purple),
    ]),
  );

  Widget _profileCard() => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
    decoration: BoxDecoration(
      color: panel, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white10)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('PERFIL DE SENSIBILIDADE', style: TextStyle(
          color: Colors.white60, fontSize: 10,
          fontWeight: FontWeight.bold, letterSpacing: 1)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: profile,
          dropdownColor: panel,
          decoration: InputDecoration(
            filled: true, fillColor: Colors.black26,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13, vertical: 5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none)),
          items: presets.keys.map((name) => DropdownMenuItem(
            value: name, child: Text(name))).toList(),
          onChanged: _selectProfile,
        ),
      ],
    ),
  );

  Widget _visualCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: pink.withValues(alpha: .25)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(children: [
          Icon(Icons.tune_rounded, color: pink),
          SizedBox(width: 9),
          Text('AJUSTES VISUAIS', style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        ]),
        const SizedBox(height: 5),
        const Text('Personalize suas referências de imagem.',
          style: TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(canWriteSettings ? Icons.check_circle : Icons.lock_outline,
                color: canWriteSettings ? Colors.greenAccent : pink, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(canWriteSettings
                ? 'Permissão de brilho do sistema ativada.'
                : 'Autorize o Sensi Control para alterar o brilho geral da tela.',
                style: const TextStyle(fontSize: 11, color: Colors.white70))),
            ]),
            if (!canWriteSettings) ...[
              const SizedBox(height: 9),
              Align(alignment: Alignment.centerLeft, child: OutlinedButton.icon(
                onPressed: _requestBrightnessPermission,
                icon: const Icon(Icons.settings, size: 16),
                label: const Text('AUTORIZAR NAS CONFIGURAÇÕES'),
              )),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        _visualSlider('Brilho da tela', brightness, Icons.wb_sunny_outlined,
          _changeBrightness),
        _visualSlider('Contraste', contrast, Icons.tonality_rounded,
          (v) => setState(() => contrast = v)),
        _visualSlider('Saturação', saturation, Icons.color_lens_outlined,
          (v) => setState(() => saturation = v)),
        _visualSlider('Nitidez', sharpness, Icons.center_focus_strong_rounded,
          (v) => setState(() => sharpness = v)),
        const SizedBox(height: 10),
        _previewCard(),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: pink, size: 17),
              SizedBox(width: 8),
              Expanded(child: Text(
                'O brilho altera a configuração geral da tela quando a autorização está ativa. '
                'Contraste e saturação ajustam a prévia ilustrativa acima; nitidez reforça suas bordas. '
                'Esses efeitos não são aplicados ao Free Fire nem a outros aplicativos.',
                style: TextStyle(color: Colors.white70, fontSize: 10, height: 1.4),
              )),
            ],
          ),
        ),
      ],
    ),
  );

  List<double> _saturationMatrix(double value) {
    final s = value / 50.0;
    final r = 0.213 * (1 - s);
    final g = 0.715 * (1 - s);
    final b = 0.072 * (1 - s);
    return [
      r + s, g, b, 0, 0,
      r, g + s, b, 0, 0,
      r, g, b + s, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  Widget _previewCard() {
    final contrastFactor = contrast / 50.0;
    final contrastOffset = 128.0 * (1.0 - contrastFactor);
    final edgeWidth = 0.5 + (sharpness / 100.0) * 2.5;
    final edgeOpacity = 0.15 + (sharpness / 100.0) * 0.55;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF100D19),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: purple.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.visibility_outlined, color: pink, size: 17),
            SizedBox(width: 7),
            Text('PRÉVIA DOS AJUSTES', style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
          ]),
          const SizedBox(height: 5),
          const Text('Ajuste os controles e observe a simulação abaixo.',
            style: TextStyle(color: Colors.white54, fontSize: 10)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ColorFiltered(
              colorFilter: ColorFilter.matrix(_saturationMatrix(saturation)),
              child: ColorFiltered(
                colorFilter: ColorFilter.matrix([
                  contrastFactor, 0, 0, 0, contrastOffset,
                  0, contrastFactor, 0, 0, contrastOffset,
                  0, 0, contrastFactor, 0, contrastOffset,
                  0, 0, 0, 1, 0,
                ]),
                child: Container(
                  height: 142,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF321C58), Color(0xFF111827), Color(0xFF7A245B)],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -20, top: -35,
                        child: Container(
                          width: 145, height: 145,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFFF4C9A),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 22, top: 22,
                        child: Container(
                          width: 72, height: 72,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: const Color(0xFF9D70FF),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: edgeOpacity),
                              width: edgeWidth,
                            ),
                          ),
                          child: const Icon(Icons.bolt_rounded,
                            size: 42, color: Colors.white),
                        ),
                      ),
                      const Positioned(
                        left: 108, bottom: 25,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SENSI CONTROL', style: TextStyle(
                              color: Colors.white, fontSize: 13,
                              fontWeight: FontWeight.w900, letterSpacing: 1)),
                            Text('Prévia de cores e detalhes', style: TextStyle(
                              color: Colors.white, fontSize: 9)),
                          ],
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white.withValues(alpha: edgeOpacity),
                                width: edgeWidth,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Simulação ilustrativa dentro do app. Não aplica filtros ao Free Fire nem altera a imagem de outros aplicativos.',
            style: TextStyle(color: Colors.white54, fontSize: 9, height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _visualSlider(String label, double value, IconData icon,
      ValueChanged<double> onChanged) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Column(children: [
      Row(children: [
        Icon(icon, color: purple, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600))),
        Text(value.round().toString(), style: const TextStyle(
          color: pink, fontWeight: FontWeight.w800)),
      ]),
      Slider(
        min: 0, max: 100, divisions: 100,
        value: value.clamp(0, 100),
        onChanged: label == 'Brilho da tela' && !canWriteSettings ? null : onChanged,
      ),
    ]),
  );

  Widget _axisCard(String title, String subtitle, double value,
      IconData icon, ValueChanged<double> onChanged) => Container(
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
    decoration: BoxDecoration(
      color: panel, borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white10)),
    child: Column(children: [
      Row(children: [
        Container(
          width: 39, height: 39,
          decoration: BoxDecoration(
            color: purple.withValues(alpha: .18),
            borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: pink)),
        const SizedBox(width: 11),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 16)),
            Text(subtitle, style: const TextStyle(
              color: Colors.white54, fontSize: 10)),
          ],
        )),
        Text(value.round().toString(), style: const TextStyle(
          color: pink, fontSize: 24, fontWeight: FontWeight.w900)),
      ]),
      Slider(
        min: 0, max: 200, divisions: 200,
        value: value.clamp(0, 200),
        label: value.round().toString(),
        onChanged: onChanged),
      const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('0', style: TextStyle(color: Colors.white38, fontSize: 9)),
          Text('100', style: TextStyle(color: Colors.white38, fontSize: 9)),
          Text('200', style: TextStyle(color: Colors.white38, fontSize: 9)),
        ],
      ),
    ]),
  );
}
