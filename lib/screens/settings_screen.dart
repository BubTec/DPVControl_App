import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../api/dpv_client.dart';
import '../models/dpv_settings.dart';
import '../state/device_controller.dart';
import '../widgets/common.dart';
import '../l10n/l10n.dart';

enum _Kind { integer, decimal, text, password }

typedef _Text = String Function(AppLocalizations l);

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
  final _Text label;
  final _Kind kind;
  final double? min;
  final double? max;
  final String? unit;
  final int? maxLength;
}

class _Group {
  const _Group(this.title, this.fields, {this.switches = const []});

  final _Text title;
  final List<_Field> fields;
  final List<(String, _Text)> switches;
}

/// Ranges follow api-specification.yaml (DeviceSettings).
final _groups = <_Group>[
  _Group((l) => l.drive, [
    _Field(
      'speedSteps',
      (l) => l.speedSteps,
      _Kind.integer,
      min: 1,
      max: 20,
    ),
    _Field(
      'minSpeedPercent',
      (l) => l.minSpeed,
      _Kind.decimal,
      min: 0.1,
      max: 1.0,
    ),
    _Field(
      'maxSpeedRpm',
      (l) => l.maxRpm,
      _Kind.integer,
      min: 1000,
      max: 50000,
      unit: 'eRPM',
    ),
    _Field(
      'batteryPowerMax',
      (l) => l.maxBatteryCurrent,
      _Kind.integer,
      min: 10,
      max: 100,
      unit: 'A',
    ),
    _Field(
      'speedUpTimeMs',
      (l) => l.speedUpTime,
      _Kind.integer,
      min: 100,
      max: 10000,
      unit: 'ms',
    ),
    _Field(
      'speedDownTimeMs',
      (l) => l.speedDownTime,
      _Kind.integer,
      min: 50,
      max: 5000,
      unit: 'ms',
    ),
    _Field(
      'maxTimeOverloadedMs',
      (l) => l.maxOverload,
      _Kind.integer,
      min: 1000,
      max: 30000,
      unit: 'ms',
    ),
    _Field(
      'standbyDelaySeconds',
      (l) => l.standbyAfter,
      _Kind.integer,
      min: 10,
      max: 600,
      unit: 's',
    ),
  ]),
  _Group((l) => l.groupBlocking, [
    _Field('jamMin', (l) => l.jamMin, _Kind.decimal, min: 0.05, max: 0.5),
    _Field(
      'jamDetectionThreshold',
      (l) => l.jamThreshold,
      _Kind.decimal,
      min: 0.1,
      max: 1.0,
    ),
  ]),
  _Group((l) => l.battery, [
    _Field('cellsInSeries', (l) => l.cellsInSeries, _Kind.integer, min: 1, max: 20),
  ]),
  _Group((l) => l.groupLedBar, [
    _Field('ledBarNum', (l) => l.ledCount, _Kind.integer, min: 1, max: 50),
    _Field('ledBarBrightness', (l) => l.brightness, _Kind.integer, min: 0, max: 255),
    _Field(
      'ledBarBrightnessSecond',
      (l) => l.brightnessSecond,
      _Kind.integer,
      min: 0,
      max: 255,
    ),
    _Field(
      'ledFrequency',
      (l) => l.pwmFrequency,
      _Kind.integer,
      min: 100,
      max: 10000,
      unit: 'Hz',
    ),
  ]),
  _Group((l) => l.groupDeviceAp, [
    _Field('wifiSSID', (_) => 'SSID', _Kind.text, maxLength: 31),
    _Field('wifiPassword', (l) => l.password, _Kind.password, maxLength: 31),
  ]),
  _Group(
    (l) => l.groupStation,
    [
      _Field('staSSID', (l) => l.staSsid, _Kind.text, maxLength: 31),
      _Field('staPassword', (l) => l.password, _Kind.password, maxLength: 63),
      _Field(
        'apAutoOffMinutes',
        (l) => l.apAutoOff,
        _Kind.integer,
        min: 0,
        max: 1440,
        unit: 'min',
      ),
    ],
    switches: [
      ('apManualOverride', (l) => l.apKeepOn),
    ],
  ),
  _Group(
    (l) => l.groupSystem,
    [
      _Field(
        'logLevel',
        (l) => l.logLevel,
        _Kind.integer,
        min: 0,
        max: 2,
      ),
      _Field(
        'standbyBlinkStartMinutes',
        (l) => l.blinkStart,
        _Kind.integer,
        min: 1,
        max: 60,
        unit: 'min',
      ),
      _Field(
        'standbyBlinkDurationSeconds',
        (l) => l.blinkDuration,
        _Kind.integer,
        min: 1,
        max: 60,
        unit: 's',
      ),
      _Field(
        'humidityWarnPercent',
        (l) => l.humidityWarn,
        _Kind.integer,
        min: 0,
        max: 95,
        unit: '% rF',
      ),
      _Field(
        'humidityWarnDelaySeconds',
        (l) => l.humidityDelay,
        _Kind.integer,
        min: 60,
        max: 1800,
        unit: 's',
      ),
    ],
    switches: [('beeperEnabled', (l) => l.beeperEnabled)],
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
            ? context.l10n.savedRestart
            : context.l10n.settingsSaved,
      );
    } else {
      reportResult(context, error);
    }
  }

  Future<void> _restoreDefaults() async {
    final ok = await confirm(
      context,
      title: context.l10n.factoryTitle,
      message: context.l10n.factoryMessage,
      action: context.l10n.reset,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final c = context.read<DeviceController>();
    final error = await c.restoreDefaultSettings();
    if (!mounted) return;
    if (error == null && c.settings != null) {
      setState(() => _adopt(c.settings!));
    }
    reportResult(context, error, context.l10n.factoryDone);
  }

  String? _validate(_Field f, String? value) {
    final text = (value ?? '').trim();
    switch (f.kind) {
      case _Kind.integer:
        final n = int.tryParse(text);
        if (n == null) return context.l10n.integerRequired;
        if (f.key == 'humidityWarnPercent' && n != 0 && n < 50) {
          return context.l10n.humidityRange;
        }
        if (f.min != null && n < f.min!) return context.l10n.atLeast(_n(f.min!));
        if (f.max != null && n > f.max!) return context.l10n.atMost(_n(f.max!));
      case _Kind.decimal:
        final n = double.tryParse(text.replaceAll(',', '.'));
        if (n == null) return context.l10n.numberRequired;
        if (f.min != null && n < f.min!) return context.l10n.atLeast(_n(f.min!));
        if (f.max != null && n > f.max!) return context.l10n.atMost(_n(f.max!));
      case _Kind.text:
      case _Kind.password:
        if ((value ?? '').length > (f.maxLength ?? 1000)) {
          return context.l10n.maxChars(f.maxLength ?? 1000);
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
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildLanguage(),
          const SizedBox(height: 24),
          Center(
            child: c.isConnected
                ? FilledButton(
                    onPressed: _reload,
                    child: Text(context.l10n.loadSettings),
                  )
                : Text(context.l10n.connectToEdit),
          ),
        ],
      );
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildLanguage(),
          const SizedBox(height: 12),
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
                  label: Text(context.l10n.saveToDevice),
                  onPressed: c.isConnected && !_saving ? _save : null,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: context.l10n.reloadFromDevice,
                onPressed: c.isConnected && !_reloading ? _reload : null,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            icon: const Icon(Icons.restore),
            label: Text(context.l10n.factorySettings),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: c.isConnected ? _restoreDefaults : null,
          ),
        ],
      ),
    );
  }

  /// App language; independent of the device, so usable without a connection.
  Widget _buildLanguage() {
    return SectionCard(
      title: context.l10n.language,
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<String>(
          // Language names are shown in their own language on purpose.
          segments: const [
            ButtonSegment(value: 'de', label: Text('Deutsch')),
            ButtonSegment(value: 'en', label: Text('English')),
          ],
          selected: {Localizations.localeOf(context).languageCode},
          onSelectionChanged: (s) => setAppLocale(Locale(s.single)),
        ),
      ),
    );
  }

  List<Widget> _buildGroup(_Group g) {
    final fields = g.fields.where((f) => _controllers.containsKey(f.key));
    final switches = g.switches.where((s) => _switches.containsKey(s.$1));
    if (fields.isEmpty && switches.isEmpty) return const [];
    return [
      SectionCard(
        title: g.title(context.l10n),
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
                      labelText: f.label(context.l10n),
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
                title: Text(label(context.l10n)),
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
        Text('${field.label(context.l10n)}: $percent %'),
        Slider(
          value: percent.toDouble(),
          min: 0,
          max: 100,
          divisions: 100,
          label: '$percent %',
          onChanged: (value) => setState(() {
            controller.text = (value * limit / 100).round().toString();
          }),
        ),
        if (field.key == 'ledBarBrightness')
          Text(
            context.l10n.ledBarZeroNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        if (raw > limit)
          Text(context.l10n.sliderOutOfRange(raw)),
      ],
    );
  }

  Widget _buildLamp() {
    return SectionCard(
      title: context.l10n.lamp,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.lampLevels(_lampLevels)),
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
                  labelText: context.l10n.lampBrightness(i),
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
