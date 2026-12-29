import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/dpv_client.dart';
import '../models/dpv_settings.dart';
import '../state/device_controller.dart';
import '../widgets/common.dart';

enum _Kind { integer, decimal, text, password }

class _Field {
  const _Field(
    this.key,
    this.label,
    this.kind, {
    this.min,
    this.max,
    this.unit,
    this.maxLength,
  });

  final String key;
  final String label;
  final _Kind kind;
  final double? min;
  final double? max;
  final String? unit;
  final int? maxLength;
}

class _Group {
  const _Group(this.title, this.fields, {this.switches = const []});

  final String title;
  final List<_Field> fields;
  final List<(String, String)> switches;
}

/// Ranges follow api-specification.yaml (DeviceSettings).
const _groups = <_Group>[
  _Group('Antrieb', [
    _Field(
      'speedSteps',
      'Geschwindigkeitsstufen',
      _Kind.integer,
      min: 1,
      max: 20,
    ),
    _Field(
      'minSpeedPercent',
      'Minimale Geschwindigkeit (Anteil)',
      _Kind.decimal,
      min: 0.1,
      max: 1.0,
    ),
    _Field(
      'maxSpeedRpm',
      'Maximale Drehzahl',
      _Kind.integer,
      min: 1000,
      max: 50000,
      unit: 'eRPM',
    ),
    _Field(
      'batteryPowerMax',
      'Max. Batteriestrom',
      _Kind.integer,
      min: 10,
      max: 100,
      unit: 'A',
    ),
    _Field(
      'speedUpTimeMs',
      'Beschleunigungszeit',
      _Kind.integer,
      min: 100,
      max: 10000,
      unit: 'ms',
    ),
    _Field(
      'speedDownTimeMs',
      'Bremszeit',
      _Kind.integer,
      min: 50,
      max: 5000,
      unit: 'ms',
    ),
    _Field(
      'maxTimeOverloadedMs',
      'Max. Überlastzeit',
      _Kind.integer,
      min: 1000,
      max: 30000,
      unit: 'ms',
    ),
    _Field(
      'standbyDelaySeconds',
      'Standby nach',
      _Kind.integer,
      min: 10,
      max: 600,
      unit: 's',
    ),
  ]),
  _Group('Blockiererkennung', [
    _Field('jamMin', 'Jam-Minimum', _Kind.decimal, min: 0.05, max: 0.5),
    _Field(
      'jamDetectionThreshold',
      'Jam-Schwelle',
      _Kind.decimal,
      min: 0.1,
      max: 1.0,
    ),
  ]),
  _Group('Akku', [
    _Field('cellsInSeries', 'Zellen in Serie', _Kind.integer, min: 1, max: 20),
  ]),
  _Group('LED-Leiste', [
    _Field('ledBarNum', 'Anzahl LEDs', _Kind.integer, min: 1, max: 50),
    _Field('ledBarBrightness', 'Helligkeit', _Kind.integer, min: 1, max: 255),
    _Field(
      'ledBarBrightnessSecond',
      'Helligkeit (zweite Stufe)',
      _Kind.integer,
      min: 1,
      max: 255,
    ),
    _Field(
      'ledFrequency',
      'PWM-Frequenz',
      _Kind.integer,
      min: 100,
      max: 10000,
      unit: 'Hz',
    ),
  ]),
  _Group('Gerät-WLAN (Access Point)', [
    _Field('wifiSSID', 'SSID', _Kind.text, maxLength: 31),
    _Field('wifiPassword', 'Passwort', _Kind.password, maxLength: 31),
  ]),
  _Group(
    'Heimnetz (Station)',
    [
      _Field('staSSID', 'SSID (leer = aus)', _Kind.text, maxLength: 31),
      _Field('staPassword', 'Passwort', _Kind.password, maxLength: 63),
      _Field(
        'apAutoOffMinutes',
        'WLAN automatisch aus nach (0 = nie)',
        _Kind.integer,
        min: 0,
        max: 1440,
        unit: 'min',
      ),
    ],
    switches: [
      ('apManualOverride', 'Access Point auch mit Heimnetz aktiv lassen'),
    ],
  ),
  _Group(
    'System',
    [
      _Field(
        'logLevel',
        'Log-Level (0 Fehler, 1 Info, 2 Debug)',
        _Kind.integer,
        min: 0,
        max: 2,
      ),
      _Field(
        'standbyBlinkStartMinutes',
        'Standby-Blinken ab',
        _Kind.integer,
        min: 1,
        max: 60,
        unit: 'min',
      ),
      _Field(
        'standbyBlinkDurationSeconds',
        'Standby-Blinken Dauer',
        _Kind.integer,
        min: 1,
        max: 60,
        unit: 's',
      ),
      _Field(
        'humidityWarnPercent',
        'Feuchte-Warnung ab (0 = aus, sonst 50–95)',
        _Kind.integer,
        min: 0,
        max: 95,
        unit: '% rF',
      ),
      _Field(
        'humidityWarnDelaySeconds',
        'Feuchte-Warnung Verzögerung',
        _Kind.integer,
        min: 60,
        max: 1800,
        unit: 's',
      ),
    ],
    switches: [('beeperEnabled', 'Piepser aktiv')],
  ),
];

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{};
  final _switches = <String, bool>{};
  final _lamp = <TextEditingController>[];
  int _lampLevels = 3;
  DpvSettings? _loaded;
  bool _saving = false;
  bool _reloading = false;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final c in _lamp) {
      c.dispose();
    }
    super.dispose();
  }

  String _fmt(DpvSettings s, _Field f) {
    switch (f.kind) {
      case _Kind.integer:
        return s.intOf(f.key).toString();
      case _Kind.decimal:
        return s.doubleOf(f.key).toString();
      case _Kind.text:
      case _Kind.password:
        return s.stringOf(f.key);
    }
  }

  void _adopt(DpvSettings s) {
    _loaded = s;
    for (final g in _groups) {
      for (final f in g.fields) {
        if (!s.has(f.key)) continue;
        final text = _fmt(s, f);
        final ctrl = _controllers.putIfAbsent(f.key, TextEditingController.new);
        ctrl.text = text;
      }
      for (final (key, _) in g.switches) {
        _switches[key] = s.boolOf(key);
      }
    }
    _lampLevels = s.lampMaxLevels;
    for (final c in _lamp) {
      c.dispose();
    }
    _lamp
      ..clear()
      ..addAll(s.lampBrightness.map((v) => TextEditingController(text: '$v')));
  }

  Future<void> _reload() async {
    final c = context.read<DeviceController>();
    setState(() => _reloading = true);
    try {
      final s = await c.client.getSettings();
      if (!mounted) return;
      setState(() => _adopt(s));
    } on DpvApiException catch (e) {
      if (mounted) reportResult(context, e.message);
    } finally {
      if (mounted) setState(() => _reloading = false);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final c = context.read<DeviceController>();
    final next = _loaded!.copy();
    for (final g in _groups) {
      for (final f in g.fields) {
        final ctrl = _controllers[f.key];
        if (ctrl == null) continue;
        switch (f.kind) {
          case _Kind.integer:
            next[f.key] = int.parse(ctrl.text.trim());
          case _Kind.decimal:
            next[f.key] = double.parse(ctrl.text.trim().replaceAll(',', '.'));
          case _Kind.text:
          case _Kind.password:
            next[f.key] = ctrl.text;
        }
      }
      for (final (key, _) in g.switches) {
        next[key] = _switches[key] ?? false;
      }
    }
    next['lampMaxLevels'] = _lampLevels;
    next['lampBrightness'] = [
      for (var i = 0; i < 10; i++)
        i == 0 || i >= _lampLevels ? 0 : int.parse(_lamp[i].text.trim()),
    ];

    final wifiChanged =
        next['wifiSSID'] != _loaded!['wifiSSID'] ||
        next['wifiPassword'] != _loaded!['wifiPassword'];

    setState(() => _saving = true);
    final error = await c.saveSettings(next);
    if (!mounted) return;
    setState(() => _saving = false);
    if (error == null) {
      _loaded = next;
      reportResult(
        context,
        null,
        wifiChanged
            ? 'Gespeichert. WLAN-Änderungen gelten nach einem Neustart des Geräts.'
            : 'Einstellungen gespeichert',
      );
    } else {
      reportResult(context, error);
    }
  }

  Future<void> _restoreDefaults() async {
    final ok = await confirm(
      context,
      title: 'Werkseinstellungen?',
      message: 'Alle Einstellungen des Geräts werden zurückgesetzt.',
      action: 'Zurücksetzen',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final c = context.read<DeviceController>();
    final error = await c.restoreDefaultSettings();
    if (!mounted) return;
    if (error == null && c.settings != null) {
      setState(() => _adopt(c.settings!));
    }
    reportResult(context, error, 'Werkseinstellungen wiederhergestellt');
  }

  String? _validate(_Field f, String? value) {
    final text = (value ?? '').trim();
    switch (f.kind) {
      case _Kind.integer:
        final n = int.tryParse(text);
        if (n == null) return 'Ganzzahl erforderlich';
        if (f.key == 'humidityWarnPercent' && n != 0 && n < 50) {
          return '0 (aus) oder 50 – 95';
        }
        if (f.min != null && n < f.min!) return 'Mindestens ${_n(f.min!)}';
        if (f.max != null && n > f.max!) return 'Höchstens ${_n(f.max!)}';
      case _Kind.decimal:
        final n = double.tryParse(text.replaceAll(',', '.'));
        if (n == null) return 'Zahl erforderlich';
        if (f.min != null && n < f.min!) return 'Mindestens ${_n(f.min!)}';
        if (f.max != null && n > f.max!) return 'Höchstens ${_n(f.max!)}';
      case _Kind.text:
      case _Kind.password:
        if ((value ?? '').length > (f.maxLength ?? 1000)) {
          return 'Höchstens ${f.maxLength} Zeichen';
        }
    }
    return null;
  }

  static String _n(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DeviceController>();

    // Take over settings the controller loaded after (re)connecting.
    if (_loaded == null && c.settings != null) {
      _adopt(c.settings!);
    }
    if (_loaded == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: c.isConnected
              ? FilledButton(
                  onPressed: _reload,
                  child: const Text('Einstellungen laden'),
                )
              : const Text('Verbinden, um Einstellungen zu bearbeiten.'),
        ),
      );
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final g in _groups) ..._buildGroup(g),
          _buildLamp(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: const Text('Auf Gerät speichern'),
                  onPressed: c.isConnected && !_saving ? _save : null,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Vom Gerät neu laden',
                onPressed: c.isConnected && !_reloading ? _reload : null,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            icon: const Icon(Icons.restore),
            label: const Text('Werkseinstellungen'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: c.isConnected ? _restoreDefaults : null,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroup(_Group g) {
    final fields = g.fields.where((f) => _controllers.containsKey(f.key));
    final switches = g.switches.where((s) => _switches.containsKey(s.$1));
    if (fields.isEmpty && switches.isEmpty) return const [];
    return [
      SectionCard(
        title: g.title,
        child: Column(
          children: [
            for (final f in fields)
              if (f.key == 'ledBarBrightness' ||
                  f.key == 'ledBarBrightnessSecond')
                _buildLedBarSlider(f)
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _controllers[f.key],
                    obscureText: f.kind == _Kind.password,
                    keyboardType: f.kind == _Kind.integer
                        ? TextInputType.number
                        : f.kind == _Kind.decimal
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : TextInputType.text,
                    inputFormatters: [
                      if (f.kind == _Kind.integer)
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                    ],
                    decoration: InputDecoration(
                      labelText: f.label,
                      suffixText: f.unit,
                      helperText: f.min != null && f.max != null
                          ? '${_n(f.min!)} – ${_n(f.max!)}'
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) => _validate(f, v),
                  ),
                ),
            for (final (key, label) in switches)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(label),
                value: _switches[key] ?? false,
                onChanged: (v) => setState(() => _switches[key] = v),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
    ];
  }

  Widget _buildLedBarSlider(_Field field) {
    final controller = _controllers[field.key]!;
    final limit = field.key == 'ledBarBrightness' ? 50 : 25;
    final raw = int.tryParse(controller.text) ?? 1;
    final percent = (raw * 100 / limit).round().clamp(0, 100);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${field.label}: $percent %'),
        Slider(
          value: percent.toDouble(),
          min: 0,
          max: 100,
          divisions: 100,
          label: '$percent %',
          onChanged: (value) => setState(() {
            controller.text = (value * limit / 100)
                .round()
                .clamp(1, limit)
                .toString();
          }),
        ),
        if (raw > limit)
          Text(
            'Der vorhandene Wert $raw liegt über dem Reglerbereich und '
            'bleibt erhalten, bis der Regler verändert wird.',
          ),
      ],
    );
  }

  Widget _buildLamp() {
    return SectionCard(
      title: 'Lampe',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Stufen inkl. „Aus": $_lampLevels'),
          Slider(
            value: _lampLevels.toDouble(),
            min: 2,
            max: 10,
            divisions: 8,
            label: '$_lampLevels',
            onChanged: (v) => setState(() => _lampLevels = v.round()),
          ),
          for (var i = 1; i < _lampLevels; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextFormField(
                controller: _lamp[i],
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Helligkeit Stufe $i',
                  helperText: '0 – 255',
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n < 0 || n > 255) return '0 – 255';
                  return null;
                },
              ),
            ),
        ],
      ),
    );
  }
}
