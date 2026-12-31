import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:malltech_flutter/core/api.dart';
import 'package:malltech_flutter/core/session.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  String _status = '';
  bool _lembrar = false;

  @override
  void initState() {
    super.initState();
    _user.text = Session.ultimoLogin();
    _lembrar = Session.deveSalvarSenha();
    if (_lembrar) {
      _pass.text = Session.ultimaSenha();
    }
  }

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final usuario = _user.text.trim();
    final senha = _pass.text;
    if (usuario.isEmpty || senha.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
      _status = 'Autenticando...';
    });
    try {
      debugPrint('LOGIN: submit usuario="$usuario"');
      final token = await Api.login(usuario, senha);
      debugPrint('LOGIN: token recebido length=${token.length}');
      if (token.isEmpty) throw ApiException('Falha na autenticação');
      Api.setCredenciais(usuario, senha);
      Session.token.value = token;
      if (_lembrar) {
        Session.salvarSenha(senha);
      } else {
        Session.salvarSenha('');
      }
      Session.salvarOpcaoLembrar(_lembrar);
      Session.token.value = token;
      _status = 'Carregando seus dados...';
      Usuario decoded;
      try {
        final raw = await Api.getBackend('/api/auth/user');
        decoded = _decodeUser(raw);
        debugPrint(
          'LOGIN: usuario decodificado nome="${decoded.nome}" login="${decoded.login}"',
        );
      } catch (e) {
        debugPrint('LOGIN: falha ao buscar usuario (nao fatal): $e');
        decoded = Usuario(
          id: 0,
          lojaId: 0,
          empreendimentoId: 0,
          login: usuario,
          nome: usuario,
          lojaNome: '',
          empreendimentoNome: '',
          isAdmin: false,
          acessos: [],
        );
      }
      Session.save(token, decoded);
      debugPrint(
        'LOGIN: Session.save ok -> token=${Session.token.value != null} usuario=${Session.usuario.value != null}',
      );
      Session.salvarUltimoLogin(usuario);
      try {
        final ok = await Api.portalLogin(usuario, senha);
        debugPrint('LOGIN: portalLogin ok=$ok');
      } catch (_) {}
      debugPrint('LOGIN: fluxo concluido (AuthGate deve mostrar Home)');
    } catch (e) {
      debugPrint('LOGIN: ERRO $e');
      Session.clear();
      setState(() {
        _error = e is ApiException
            ? e.message
            : 'Sem conexão com o servidor. Verifique internet/Wi-Fi. (${e.runtimeType})';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _status = '';
        });
      }
    }
  }

  Usuario _decodeUser(String raw) {
    final json = _safeDecode(raw);
    final data = json['data'] is Map ? json['data'] as Map : json;
    return Session.parseUsuario(data.cast<String, dynamic>());
  }

  Map<String, dynamic> _safeDecode(String raw) {
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusText = _error ?? _status;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.55),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/logo_malltech.png',
                      width: 180,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Acesso ao Malltech',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Informe suas credenciais para continuar',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _user,
                      enabled: !_loading,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      decoration: const InputDecoration(
                        labelText: 'Usuário',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _pass,
                      enabled: !_loading,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(
                        labelText: 'Senha',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _obscure ? 'Mostrar senha' : 'Ocultar senha',
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: scheme.onSurfaceVariant,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _loading
                            ? null
                            : () => ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Entre em contato com a administração do shopping',
                                  ),
                                ),
                              ),
                        child: const Text('Esqueci minha senha.'),
                      ),
                    ),
                    Row(
                      children: [
                        Checkbox(
                          value: _lembrar,
                          onChanged: _loading
                              ? null
                              : (v) => setState(() => _lembrar = v ?? false),
                        ),
                        Text(
                          'Lembrar senha',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: statusText.isEmpty
                          ? const SizedBox.shrink()
                          : Padding(
                              key: ValueKey(statusText),
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                statusText,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: _error != null
                                      ? scheme.error
                                      : scheme.onSurfaceVariant,
                                  fontWeight: _error != null
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text('Carregando...'),
                                ],
                              )
                            : const Text(
                                'Entrar',
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
