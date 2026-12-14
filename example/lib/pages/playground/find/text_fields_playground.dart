import 'package:flutter/widgets.dart';
import 'package:material_3_expressive/material_3_expressive.dart';

import '../../../widgets/playground/controls/play_enum_choice.dart';
import '../../../widgets/playground/controls/play_slider.dart';
import '../../../widgets/playground/controls/play_text_field.dart';
import '../../../widgets/playground/playground.dart';

/// Input line modes shown in the playground.
enum _LineMode {
  single,
  multi,
  area;

  /// Multi-line grows without a limit; the text area is fixed at 4 lines.
  int? get maxLines => switch (this) {
    _LineMode.single => 1,
    _LineMode.multi => null,
    _LineMode.area => 4,
  };

  int? get minLines => this == _LineMode.area ? 4 : null;
}

/// Live playground for [M3ETextField].
class TextFieldsPlayground extends PlaygroundWidget {
  /// Creates the text fields playground.
  const TextFieldsPlayground({super.key});

  @override
  PlaygroundState<TextFieldsPlayground> createState() =>
      _TextFieldsPlaygroundState();
}

class _TextFieldsPlaygroundState extends PlaygroundState<TextFieldsPlayground> {
  M3ETextFieldVariant _variant = M3ETextFieldVariant.filled;
  _LineMode _lines = _LineMode.single;
  M3ETextFieldSlotAlignment _iconAlignment = M3ETextFieldSlotAlignment.center;
  M3ETextFieldSlotAlignment _affixAlignment =
      M3ETextFieldSlotAlignment.firstLine;
  bool _enabled = true;
  bool _readOnly = false;
  bool _required = false;
  bool _obscure = false;
  bool _passwordToggle = false;
  bool _showLeading = true;
  bool _showTrailing = false;
  bool _clearButton = false;
  bool _showError = false;
  bool _errorIcon = true;
  bool _supportingOnFocus = false;
  bool _counter = false;
  bool _form = false;
  String? _saved;
  double _density = 0;
  String _label = 'Full name';
  String _supporting = 'As it appears on your ID';
  String _error = 'Enter a valid value';
  String _prefix = '';
  String _suffix = '';
  String _placeholder = '';

  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _nonEmpty(String value) => value.isEmpty ? null : value;

  bool get _singleLine => _lines == _LineMode.single;

  bool get _hasIcons =>
      _showLeading ||
      _showTrailing ||
      _clearButton ||
      (_singleLine && _passwordToggle);

  bool get _hasAffix => _prefix.isNotEmpty || _suffix.isNotEmpty;

  String get _sample {
    final buffer = StringBuffer()
      ..writeln(_form ? 'M3ETextFormField(' : 'M3ETextField(')
      ..writeln('  label: ${playDartString(_label)},')
      ..writeln('  variant: M3ETextFieldVariant.${_variant.name},');
    void add(bool when, String line) {
      if (when) {
        buffer.writeln('  $line,');
      }
    }

    add(!_showError, 'supportingText: ${playDartString(_supporting)}');
    add(_showError, 'errorText: ${playDartString(_error)}');
    add(_showError && !_errorIcon, 'showErrorIcon: false');
    add(!_enabled, 'enabled: false');
    add(_enabled && _readOnly, 'readOnly: true');
    add(_required, 'isRequired: true');
    add(
      _form,
      "validator: (String? value) =>\n"
      "      value == null || value.isEmpty ? 'Required' : null",
    );
    add(_singleLine && _obscure, 'obscureText: true');
    add(_singleLine && _passwordToggle, 'showPasswordToggle: true');
    add(_showLeading, 'leading: const Icon(M3EIcons.search)');
    add(_showTrailing, 'trailing: const Icon(M3EIcons.mic)');
    add(_clearButton, 'showClearButton: true');
    add(!_showError && _supportingOnFocus, 'supportingTextOnFocusOnly: true');
    add(_counter, 'maxLength: 20');
    add(_prefix.isNotEmpty, 'prefixText: ${playDartString(_prefix)}');
    add(_suffix.isNotEmpty, 'suffixText: ${playDartString(_suffix)}');
    add(
      _placeholder.isNotEmpty,
      'placeholder: ${playDartString(_placeholder)}',
    );
    add(_lines != _LineMode.single, 'maxLines: ${_lines.maxLines}');
    add(_lines == _LineMode.area, 'minLines: ${_lines.minLines}');
    add(_density != 0, 'density: ${_density.round()}');
    add(
      !_singleLine &&
          _hasIcons &&
          _iconAlignment != M3ETextFieldSlotAlignment.center,
      'iconAlignment: M3ETextFieldSlotAlignment.${_iconAlignment.name}',
    );
    add(
      !_singleLine &&
          _hasAffix &&
          _affixAlignment != M3ETextFieldSlotAlignment.firstLine,
      'affixAlignment: M3ETextFieldSlotAlignment.${_affixAlignment.name}',
    );
    buffer.write(');');
    return buffer.toString();
  }

  @override
  Widget buildPreview(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: _buildField(),
    );
  }

  @override
  List<PlaySnippet> get snippets => <PlaySnippet>[
    PlaySnippet(
      label: _form ? 'Text form field' : 'Text field',
      code: '$kPlaySnippetImport\n\n$_sample',
    ),
  ];

  @override
  List<Widget> buildControls(BuildContext context) {
    return <Widget>[
      PlayControlGroup(title: 'Appearance', children: _appearanceControls()),
      PlayControlGroup(title: 'State', children: _stateControls()),
      PlayControlGroup(title: 'Icons', children: _iconControls()),
      PlayControlGroup(title: 'Content', children: _contentControls()),
    ];
  }

  Widget _buildField() => _form ? _buildForm() : _buildTextField();

  static String? _requiredValidator(String? value) =>
      value == null || value.isEmpty ? 'Required' : null;

  void _submit() {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      setState(() => _saved = null);
      return;
    }
    form.save();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() => _saved = null);
  }

  Widget _buildForm() {
    final bool obscure = _obscure && _lines == _LineMode.single;
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          M3ETextFormField(
            controller: _controller,
            validator: _requiredValidator,
            onSaved: (String? value) => setState(() => _saved = value),
            label: _label,
            supportingText: _showError ? null : _supporting,
            errorText: _showError ? _error : null,
            showErrorIcon: _errorIcon,
            variant: _variant,
            enabled: _enabled,
            readOnly: _enabled && _readOnly,
            isRequired: _required,
            obscureText: obscure,
            showPasswordToggle: _passwordToggle && _lines == _LineMode.single,
            leading: _showLeading ? const Icon(M3EIcons.search) : null,
            trailing: _showTrailing ? const Icon(M3EIcons.mic) : null,
            showClearButton: _clearButton,
            supportingTextOnFocusOnly: _supportingOnFocus,
            maxLength: _counter ? 20 : null,
            prefixText: _nonEmpty(_prefix),
            suffixText: _nonEmpty(_suffix),
            placeholder: _nonEmpty(_placeholder),
            maxLines: obscure ? 1 : _lines.maxLines,
            minLines: obscure ? null : _lines.minLines,
            density: _density.round(),
            iconAlignment: _iconAlignment,
            affixAlignment: _affixAlignment,
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              M3EButton(
                style: M3EButtonStyle.tonal,
                onPressed: _submit,
                child: const Text('Validate'),
              ),
              const SizedBox(width: 8),
              M3EButton(
                style: M3EButtonStyle.text,
                onPressed: _resetForm,
                child: const Text('Reset'),
              ),
            ],
          ),
          if (_saved != null) ...<Widget>[
            const SizedBox(height: 8),
            Text('Saved: ${playDartString(_saved!)}'),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField() {
    final bool obscure = _obscure && _lines == _LineMode.single;
    return M3ETextField(
      controller: _controller,
      label: _label,
      supportingText: _showError ? null : _supporting,
      errorText: _showError ? _error : null,
      showErrorIcon: _errorIcon,
      variant: _variant,
      enabled: _enabled,
      readOnly: _enabled && _readOnly,
      isRequired: _required,
      obscureText: obscure,
      showPasswordToggle: _passwordToggle && _lines == _LineMode.single,
      leading: _showLeading ? const Icon(M3EIcons.search) : null,
      trailing: _showTrailing ? const Icon(M3EIcons.mic) : null,
      showClearButton: _clearButton,
      supportingTextOnFocusOnly: _supportingOnFocus,
      maxLength: _counter ? 20 : null,
      prefixText: _nonEmpty(_prefix),
      suffixText: _nonEmpty(_suffix),
      placeholder: _nonEmpty(_placeholder),
      maxLines: obscure ? 1 : _lines.maxLines,
      minLines: obscure ? null : _lines.minLines,
      density: _density.round(),
      iconAlignment: _iconAlignment,
      affixAlignment: _affixAlignment,
    );
  }

  static String _alignmentLabel(M3ETextFieldSlotAlignment v) => switch (v) {
    M3ETextFieldSlotAlignment.firstLine => 'first line',
    M3ETextFieldSlotAlignment.center => 'center',
    M3ETextFieldSlotAlignment.bottom => 'bottom',
  };

  List<Widget> _appearanceControls() {
    return <Widget>[
      PlayEnumChoice<M3ETextFieldVariant>(
        label: 'Variant',
        value: _variant,
        values: M3ETextFieldVariant.values,
        labelOf: (M3ETextFieldVariant v) => v.name,
        onChanged: (M3ETextFieldVariant v) => setState(() => _variant = v),
      ),
      PlayEnumChoice<_LineMode>(
        label: 'Input lines',
        value: _lines,
        values: _LineMode.values,
        labelOf: (_LineMode v) => switch (v) {
          _LineMode.single => 'single',
          _LineMode.multi => 'multi-line',
          _LineMode.area => 'text area',
        },
        onChanged: (_LineMode v) => setState(() => _lines = v),
      ),
      if (!_singleLine && _hasIcons)
        PlayEnumChoice<M3ETextFieldSlotAlignment>(
          label: 'Icon alignment',
          value: _iconAlignment,
          values: M3ETextFieldSlotAlignment.values,
          labelOf: _alignmentLabel,
          onChanged: (M3ETextFieldSlotAlignment v) =>
              setState(() => _iconAlignment = v),
        ),
      if (!_singleLine && _hasAffix)
        PlayEnumChoice<M3ETextFieldSlotAlignment>(
          label: 'Prefix/suffix alignment',
          value: _affixAlignment,
          values: M3ETextFieldSlotAlignment.values,
          labelOf: _alignmentLabel,
          onChanged: (M3ETextFieldSlotAlignment v) =>
              setState(() => _affixAlignment = v),
        ),
      PlaySlider(
        label: 'Density',
        value: _density,
        min: -3,
        max: 0,
        divisions: 3,
        onChanged: (double v) => setState(() => _density = v),
      ),
    ];
  }

  List<Widget> _stateControls() {
    return <Widget>[
      PlaySwitchItem(
        label: 'Enabled',
        value: _enabled,
        onChanged: (bool v) => setState(() => _enabled = v),
      ),
      if (_enabled)
        PlaySwitchItem(
          label: 'Read only',
          value: _readOnly,
          onChanged: (bool v) => setState(() => _readOnly = v),
        ),
      PlaySwitchItem(
        label: 'Required',
        value: _required,
        onChanged: (bool v) => setState(() => _required = v),
      ),
      PlaySwitchItem(
        label: 'Form field',
        description: 'M3ETextFormField in a Form with a required validator',
        value: _form,
        onChanged: (bool v) => setState(() {
          _form = v;
          _saved = null;
        }),
      ),
      PlaySwitchItem(
        label: 'Error',
        value: _showError,
        onChanged: (bool v) => setState(() => _showError = v),
      ),
      PlaySwitchItem(
        label: 'Character counter (20)',
        value: _counter,
        onChanged: (bool v) => setState(() => _counter = v),
      ),
      if (!_showError)
        PlaySwitchItem(
          label: 'Supporting text on focus only',
          value: _supportingOnFocus,
          onChanged: (bool v) => setState(() => _supportingOnFocus = v),
        ),
    ];
  }

  List<Widget> _iconControls() {
    return <Widget>[
      PlaySwitchItem(
        label: 'Leading icon',
        value: _showLeading,
        onChanged: (bool v) => setState(() => _showLeading = v),
      ),
      PlaySwitchItem(
        label: 'Trailing icon',
        value: _showTrailing,
        onChanged: (bool v) => setState(() => _showTrailing = v),
      ),
      PlaySwitchItem(
        label: 'Clear button',
        value: _clearButton,
        onChanged: (bool v) => setState(() => _clearButton = v),
      ),
      if (_showError)
        PlaySwitchItem(
          label: 'Error icon',
          value: _errorIcon,
          onChanged: (bool v) => setState(() => _errorIcon = v),
        ),
      if (_singleLine) ...<Widget>[
        PlaySwitchItem(
          label: 'Obscure text',
          description: 'Single-line fields only',
          value: _obscure,
          onChanged: (bool v) => setState(() => _obscure = v),
        ),
        PlaySwitchItem(
          label: 'Password toggle',
          value: _passwordToggle,
          onChanged: (bool v) => setState(() => _passwordToggle = v),
        ),
      ],
    ];
  }

  List<Widget> _contentControls() {
    return <Widget>[
      PlayTextField(
        label: 'Label',
        value: _label,
        onChanged: (String v) => setState(() => _label = v),
      ),
      if (!_showError)
        PlayTextField(
          label: 'Supporting text',
          value: _supporting,
          onChanged: (String v) => setState(() => _supporting = v),
        ),
      if (_showError)
        PlayTextField(
          label: 'Error text',
          value: _error,
          onChanged: (String v) => setState(() => _error = v),
        ),
      PlayTextField(
        label: 'Prefix',
        value: _prefix,
        onChanged: (String v) => setState(() => _prefix = v),
      ),
      PlayTextField(
        label: 'Suffix',
        value: _suffix,
        onChanged: (String v) => setState(() => _suffix = v),
      ),
      PlayTextField(
        label: 'Placeholder',
        value: _placeholder,
        onChanged: (String v) => setState(() => _placeholder = v),
      ),
    ];
  }
}
