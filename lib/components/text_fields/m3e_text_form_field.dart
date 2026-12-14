import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'm3e_text_fields.dart';

/// An [M3ETextField] wrapped in a [FormField], for use inside a [Form].
///
/// Adds [validator], [onSaved], [autovalidateMode], [forceErrorText] and
/// [initialValue] to the regular text field. A validation error is shown in
/// the field's error slot, taking priority over [M3ETextField.errorText].
/// [FormFieldState.reset] restores the text the field started with.
///
/// Every other parameter behaves as on [M3ETextField].
class M3ETextFormField extends FormField<String> {
  /// Creates a text field that takes part in the enclosing [Form].
  ///
  /// Pass either [controller] or [initialValue], not both. With a
  /// [controller], the field starts from (and resets to) the controller's
  /// text at creation.
  M3ETextFormField({
    this.controller,
    String? initialValue,
    FocusNode? focusNode,
    String? label,
    String? supportingText,
    String? errorText,
    Widget? leading,
    Widget? trailing,
    M3ETextFieldVariant variant = M3ETextFieldVariant.filled,
    bool obscureText = false,
    super.enabled = true,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onFieldSubmitted,
    TapRegionCallback? onTapOutside,
    int? maxLines = 1,
    int? minLines,
    bool readOnly = false,
    bool autofocus = false,
    bool isRequired = false,
    String? prefixText,
    String? suffixText,
    String? prefixSemanticsLabel,
    String? suffixSemanticsLabel,
    String? placeholder,
    int? maxLength,
    bool? showCounter,
    M3ETextFieldCounterLabelBuilder counterSemanticsLabelBuilder =
        m3eTextFieldCounterLabel,
    bool supportingTextOnFocusOnly = false,
    bool showErrorIcon = true,
    bool showClearButton = false,
    bool showPasswordToggle = false,
    String clearButtonSemanticsLabel = 'Clear',
    String showPasswordSemanticsLabel = 'Show password',
    String hidePasswordSemanticsLabel = 'Hide password',
    String errorIconSemanticsLabel = 'Error',
    MouseCursor? mouseCursor,
    EditableTextContextMenuBuilder? contextMenuBuilder =
        m3eDefaultTextFieldContextMenuBuilder,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextAlign textAlign = TextAlign.start,
    int? density,
    M3ETextFieldSlotAlignment? iconAlignment,
    M3ETextFieldSlotAlignment? affixAlignment,
    M3ETextFieldTheme? theme,
    VoidCallback? onTap,
    VoidCallback? onEditingComplete,
    super.validator,
    super.onSaved,
    super.autovalidateMode,
    super.forceErrorText,
    super.key,
  }) : assert(
         initialValue == null || controller == null,
         'Pass either a controller or an initialValue, not both.',
       ),
       super(
         initialValue: controller?.text ?? initialValue ?? '',
         builder: (FormFieldState<String> field) {
           final state = field as _M3ETextFormFieldState;
           return M3ETextField(
             controller: state._effectiveController,
             focusNode: focusNode,
             label: label,
             supportingText: supportingText,
             errorText: field.errorText ?? errorText,
             leading: leading,
             trailing: trailing,
             variant: variant,
             obscureText: obscureText,
             enabled: enabled,
             keyboardType: keyboardType,
             textInputAction: textInputAction,
             inputFormatters: inputFormatters,
             onChanged: onChanged,
             onSubmitted: onFieldSubmitted,
             onTapOutside: onTapOutside,
             maxLines: maxLines,
             minLines: minLines,
             readOnly: readOnly,
             autofocus: autofocus,
             isRequired: isRequired,
             prefixText: prefixText,
             suffixText: suffixText,
             prefixSemanticsLabel: prefixSemanticsLabel,
             suffixSemanticsLabel: suffixSemanticsLabel,
             placeholder: placeholder,
             maxLength: maxLength,
             showCounter: showCounter,
             counterSemanticsLabelBuilder: counterSemanticsLabelBuilder,
             supportingTextOnFocusOnly: supportingTextOnFocusOnly,
             showErrorIcon: showErrorIcon,
             showClearButton: showClearButton,
             showPasswordToggle: showPasswordToggle,
             clearButtonSemanticsLabel: clearButtonSemanticsLabel,
             showPasswordSemanticsLabel: showPasswordSemanticsLabel,
             hidePasswordSemanticsLabel: hidePasswordSemanticsLabel,
             errorIconSemanticsLabel: errorIconSemanticsLabel,
             mouseCursor: mouseCursor,
             contextMenuBuilder: contextMenuBuilder,
             textCapitalization: textCapitalization,
             textAlign: textAlign,
             density: density,
             iconAlignment: iconAlignment,
             affixAlignment: affixAlignment,
             theme: theme,
             onTap: onTap,
             onEditingComplete: onEditingComplete,
           );
         },
       );

  /// Controls the text. When null, the field creates its own, seeded with
  /// [initialValue].
  final TextEditingController? controller;

  @override
  FormFieldState<String> createState() => _M3ETextFormFieldState();
}

class _M3ETextFormFieldState extends FormFieldState<String> {
  TextEditingController? _ownController;
  // Captured once: a rebuilt widget re-reads the controller's current text
  // as its initialValue, which reset() must not return to.
  late final String _initialText;

  M3ETextFormField get _formField => super.widget as M3ETextFormField;

  TextEditingController get _effectiveController =>
      _formField.controller ?? _ownController!;

  @override
  void initState() {
    super.initState();
    _initialText = widget.initialValue ?? '';
    if (_formField.controller == null) {
      _ownController = TextEditingController(text: widget.initialValue);
    }
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(M3ETextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_formField.controller == oldWidget.controller) {
      return;
    }
    (oldWidget.controller ?? _ownController)?.removeListener(
      _handleControllerChanged,
    );
    if (oldWidget.controller != null && _formField.controller == null) {
      _ownController = TextEditingController.fromValue(
        oldWidget.controller!.value,
      );
    }
    if (_formField.controller != null) {
      setValue(_formField.controller!.text);
      if (oldWidget.controller == null) {
        _ownController?.dispose();
        _ownController = null;
      }
    }
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _ownController?.dispose();
    super.dispose();
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_effectiveController.text != value) {
      _effectiveController.value = TextEditingValue(text: value ?? '');
    }
  }

  @override
  void reset() {
    _effectiveController.value = TextEditingValue(text: _initialText);
    super.reset();
    // super.reset() takes the latest widget's initialValue; keep the field's
    // value in step with the restored text instead.
    setValue(_initialText);
  }

  /// Typing, the clear button and programmatic edits all reach the form.
  void _handleControllerChanged() {
    if (_effectiveController.text != value) {
      didChange(_effectiveController.text);
    }
  }
}
