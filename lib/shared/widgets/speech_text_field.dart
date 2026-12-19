import 'dart:async';

import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'permission_dialog.dart';

/// Junta o texto que já estava no campo com o que foi falado.
/// [digitsOnly]: campos de número (telefone, CEP) ficam só com os dígitos falados.
@visibleForTesting
String joinSpoken(String base, String spoken, {bool digitsOnly = false}) {
  if (digitsOnly) {
    // Número falado substitui o que havia (juntar "(11) 9999" com "9999" estragaria o número).
    final digits = spoken.replaceAll(RegExp(r'\D'), '');
    return digits.isEmpty ? base : digits;
  }
  final words = spoken.trim();
  if (words.isEmpty) return base;
  if (base.isEmpty) return words;
  return base.endsWith(' ') || base.endsWith('\n')
      ? '$base$words'
      : '$base $words';
}

/// Campo de texto com microfone de "segurar para falar": enquanto o dedo está no botão
/// o app escuta e escreve; ao soltar, para. Serve de campo comum também (sem [controller]
/// ele cria o seu, começando em [initialValue]).
class SpeechTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final String labelText;
  final String? hintText;
  final String? helperText;
  final IconData? prefixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onSubmitted;
  final Widget? suffixAction;
  final String? errorText;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final TextStyle? style;
  final EdgeInsetsGeometry? contentPadding;
  final double iconSize;
  final double micSize;

  /// Telefone, CEP, número: só dígitos.
  final bool digitsOnly;

  const SpeechTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.onChanged,
    required this.labelText,
    this.hintText,
    this.helperText,
    this.prefixIcon,
    this.validator,
    this.onSubmitted,
    this.suffixAction,
    this.errorText,
    this.focusNode,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.maxLines,
    this.minLines,
    this.maxLength,
    this.style,
    this.contentPadding,
    this.iconSize = 24,
    this.micSize = 48,
    this.digitsOnly = false,
  });

  @override
  State<SpeechTextField> createState() => _SpeechTextFieldState();
}

class _SpeechTextFieldState extends State<SpeechTextField> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  TextEditingController? _ownController;
  bool _isListening = false;
  bool _isInitialized = false;

  /// O dedo ainda está apertando o botão?
  bool _holding = false;
  DateTime _pressedAt = DateTime.now();
  int _failures = 0;

  /// Texto do campo no começo desta rodada de escuta.
  String _base = '';

  TextEditingController get _c =>
      widget.controller ??
      (_ownController ??= TextEditingController(text: widget.initialValue));

  @override
  void dispose() {
    _holding = false;
    _speech.cancel();
    _ownController?.dispose();
    super.dispose();
  }

  // ---- microfone: segurou fala, soltou para --------------------------------

  Future<bool> _askPermission() async {
    var status = await Permission.microphone.status;
    if (status.isGranted) return true;
    if (!mounted) return false;
    if (status.isPermanentlyDenied) {
      final open = await PermissionDialog.show(
        context: context,
        title: context.tr('Permissão Necessária'),
        content:
            'Para usar a digitação por voz, precisamos acessar o microfone.',
        icon: Icons.mic_off,
      );
      if (open) await openAppSettings();
      return false;
    }
    final ok = await PermissionDialog.show(
      context: context,
      title: context.tr('Digitação por Voz'),
      content: 'Gostaria de usar o microfone para preencher este campo?',
      icon: Icons.mic,
    );
    if (!ok) return false;
    status = await Permission.microphone.request();
    if (!status.isGranted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Permissão de microfone negada'))),
      );
    }
    return status.isGranted;
  }

  Future<void> _onPressStart() async {
    if (_holding) return;
    _holding = true;
    _pressedAt = DateTime.now();
    _failures = 0;
    HapticFeedback.selectionClick();
    if (!await _askPermission()) {
      _holding = false;
      return;
    }
    if (!_isInitialized) {
      _isInitialized = await _speech.initialize(
        onStatus: _onStatus,
        onError: _onError,
      );
    }
    // Soltou enquanto o aviso de permissão ou o reconhecedor preparavam: não escuta.
    if (!_holding || !mounted) return;
    if (!_isInitialized) {
      _holding = false;
      return;
    }
    _beginListening();
  }

  Future<void> _onPressEnd() async {
    if (!_holding) return;
    _holding = false;
    if (mounted) setState(() => _isListening = false);
    HapticFeedback.selectionClick();
    // Toque rápido: ensina a segurar.
    if (DateTime.now().difference(_pressedAt) <
            const Duration(milliseconds: 400) &&
        mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content:
              Text(context.tr('Segure o microfone e fale. Solte para parar.')),
          duration: const Duration(seconds: 2),
        ));
    }
    try {
      await _speech.stop();
    } catch (e) {
      debugPrint('Voz: $e');
    }
  }

  void _beginListening() {
    _base = _c.text;
    setState(() => _isListening = true);
    _speech.listen(
      onResult: _onResult,
      localeId: context.lang.speechId,
      // O Android corta sozinho no silêncio; enquanto o dedo estiver no botão, recomeça.
      listenFor: const Duration(minutes: 2),
      pauseFor: const Duration(seconds: 30),
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        cancelOnError: false,
        listenMode: stt.ListenMode.dictation,
      ),
    );
  }

  void _onResult(dynamic val) {
    final words = val.recognizedWords as String;
    final text = joinSpoken(_base, words, digitsOnly: widget.digitsOnly);
    _failures = 0;
    _c.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onChanged?.call(text);
    // Frase fechada: a próxima rodada continua depois dela.
    if (val.finalResult == true) _base = text;
  }

  void _onStatus(String status) {
    if (status != stt.SpeechToText.doneStatus &&
        status != stt.SpeechToText.notListeningStatus) {
      return;
    }
    if (_holding) {
      _restartSoon();
    } else if (mounted && _isListening) {
      setState(() => _isListening = false);
    }
  }

  void _onError(dynamic error) {
    debugPrint('Voz: $error');
    if (_holding) {
      _failures++;
      _restartSoon();
    } else if (mounted && _isListening) {
      setState(() => _isListening = false);
    }
  }

  void _restartSoon() {
    if (_failures >= 5) {
      // Muitos erros seguidos (sem internet, sem reconhecedor): desiste e solta o botão.
      _holding = false;
      if (mounted) setState(() => _isListening = false);
      return;
    }
    Future.delayed(const Duration(milliseconds: 350), () {
      if (_holding && mounted && !_speech.isListening) _beginListening();
    });
  }

  // ---- tela ----------------------------------------------------------------

  Widget _micButton(BuildContext context) {
    final listening = _isListening;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: context.tr('Digitação por voz'),
      hint: context.tr('Segure e fale. Solte para parar.'),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _onPressStart(),
        onPointerUp: (_) => _onPressEnd(),
        onPointerCancel: (_) => _onPressEnd(),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: widget.micSize,
            height: widget.micSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: listening
                  ? Colors.red
                  : scheme.primaryContainer.withValues(alpha: 0.6),
            ),
            child: Icon(
              listening ? Icons.mic : Icons.mic_none,
              size: widget.iconSize,
              color: listening ? Colors.white : scheme.primary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _c,
      focusNode: widget.focusNode,
      keyboardType: widget.keyboardType ??
          ((widget.maxLines ?? 2) > 1
              ? TextInputType.multiline
              : TextInputType.text),
      textCapitalization: widget.textCapitalization,
      textInputAction: widget.textInputAction ??
          ((widget.maxLines ?? 2) > 1
              ? TextInputAction.newline
              : TextInputAction.next),
      style: widget.style,
      decoration: InputDecoration(
        errorText: widget.errorText,
        errorMaxLines: 3,
        labelText: widget.labelText,
        hintText: widget.hintText,
        helperText: _isListening
            ? context.tr('Ouvindo… solte o microfone para parar')
            : widget.helperText,
        helperMaxLines: 2,
        counterText: widget.maxLength != null ? '' : null,
        contentPadding: widget.contentPadding,
        alignLabelWithHint: (widget.maxLines ?? 1) > 1,
        prefixIcon: widget.prefixIcon != null ? Icon(widget.prefixIcon) : null,
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.suffixAction != null) widget.suffixAction!,
            _micButton(context),
            const SizedBox(width: 4),
          ],
        ),
      ),
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
    );
  }
}
