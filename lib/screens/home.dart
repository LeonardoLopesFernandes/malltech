import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:malltech_flutter/core/session.dart';

String _nomeExibicao(String nome) {
  var limpo = nome.split('@').first;
  limpo = limpo.replaceAll(RegExp(r'[^A-Za-zÀ-ÿ\s]'), ' ');
  limpo = limpo.replaceAll(RegExp(r'\s+'), ' ').trim();
  return limpo.isEmpty ? nome : limpo;
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _logout(BuildContext context) {
    Session.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final items = _modules(context);
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final sair = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Sair do app'),
            content: const Text('Deseja realmente sair do aplicativo?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Sair'),
              ),
            ],
          ),
        );
        if (sair == true && context.mounted) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: ValueListenableBuilder(
            valueListenable: Session.usuario,
            builder: (_, user, __) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _nomeExibicao(user?.nome ?? ''),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if ((user?.lojaNome ?? '').isNotEmpty)
                  Text(
                    user!.lojaNome,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Sair',
              onPressed: () => _logout(context),
            ),
          ],
        ),
        body: GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          physics: const AlwaysScrollableScrollPhysics(),
          cacheExtent: 500,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 230,
            mainAxisExtent: 166,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) => _ModuleCard(module: items[index]),
        ),
      ),
    );
  }

  List<_Module> _modules(BuildContext context) {
    return [
      _Module(
        'Boletos',
        '2ª via e pagamentos',
        Icons.receipt_long,
        () => Navigator.pushNamed(context, '/boletos'),
      ),
      _Module(
        'Comunicados',
        'Avisos do shopping',
        Icons.campaign,
        () => Navigator.pushNamed(context, '/comunicados'),
      ),
      _Module(
        'Correspondência',
        'Retirada e devolução',
        Icons.mail,
        () => Navigator.pushNamed(context, '/correspondencia'),
      ),
      _Module(
        'Arquivos',
        'Arquivos e manuais',
        Icons.folder_open,
        () => Navigator.pushNamed(context, '/arquivos'),
      ),
      _Module(
        'Fale Conosco',
        'Chamados e dúvidas',
        Icons.chat,
        () => Navigator.pushNamed(context, '/fale'),
      ),
      _Module(
        'Palestras e Cursos',
        'Inscrições e eventos',
        Icons.school,
        () => Navigator.pushNamed(context, '/cursos'),
      ),
      _Module(
        'Pedidos',
        'Acompanhar e executar',
        Icons.assignment,
        () => Navigator.pushNamed(context, '/pedidos'),
      ),
      _Module(
        'Trabalhe Conosco',
        'Vagas e cadastros',
        Icons.work,
        () => Navigator.pushNamed(context, '/trabalhe'),
      ),
      _Module(
        'Configurações',
        'Perfil e senha',
        Icons.settings,
        () => Navigator.pushNamed(context, '/configuracoes'),
      ),
      _Module(
        'Vitrine',
        'Produtos da loja',
        Icons.store,
        () => Navigator.pushNamed(context, '/guia'),
      ),
    ];
  }
}

class _ModuleCard extends StatelessWidget {
  final _Module module;

  const _ModuleCard({required this.module});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
    );
    return Material(
      color: scheme.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: module.onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(module.icon, size: 25, color: theme.primaryColor),
              ),
              const SizedBox(height: 10),
              Text(
                module.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                module.descricao,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Module {
  final String label;
  final String descricao;
  final IconData icon;
  final VoidCallback onTap;
  _Module(this.label, this.descricao, this.icon, this.onTap);
}
