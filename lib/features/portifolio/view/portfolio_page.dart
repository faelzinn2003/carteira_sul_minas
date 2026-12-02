import 'package:flutter/material.dart';
import '../../attachment/attachment_service.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../data/portfolio_repository.dart';
import '../model/asset_position.dart';
import '../viewmodel/portfolio_viewmodel.dart';
import 'asset_form_page.dart';

class PortfolioPage extends StatefulWidget {
  final String uid;
  final PortfolioViewModel viewModel;
  final AuthViewModel authViewModel;
  final AttachmentService attachmentService;

  const PortfolioPage({
    super.key,
    required this.uid,
    required this.viewModel,
    required this.authViewModel,
    required this.attachmentService,
  });

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadPortfolio(widget.uid);
    widget.viewModel.refreshQuote();
  }

  Future<void> _openForm({AssetPosition? existing}) async {
    final saved = await Navigator.of(context).push<AssetPosition>(
      MaterialPageRoute(
        builder: (_) => AssetFormPage(
          ownerId: widget.uid,
          initialPosition: existing,
          attachmentService: widget.attachmentService,
        ),
      ),
    );
    if (saved != null) {
      await widget.viewModel.savePosition(widget.uid, saved);
    }
  }

  Future<void> _logout() async {
    await widget.viewModel.clearCacheOnLogout(widget.uid);
    await widget.authViewModel.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Carteira Sul-Minas'),
            actions: [
              IconButton(
                onPressed: () => vm.loadPortfolio(widget.uid),
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _openForm(),
            child: const Icon(Icons.add),
          ),
          body: Column(
            children: [
              _QuoteBar(viewModel: vm),
              if (vm.origin == DataOrigin.cache)
                Container(
                  width: double.infinity,
                  color: Colors.amber.shade100,
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    vm.bannerMessage ??
                        'Dados em cache local (${vm.cachedAt?.toIso8601String() ?? ''})',
                  ),
                ),
              Expanded(child: _buildBody(vm)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(PortfolioViewModel vm) {
    switch (vm.state) {
      case PortfolioViewState.loading:
        return const Center(child: CircularProgressIndicator());
      case PortfolioViewState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(vm.errorMessage ?? 'Falha ao carregar dados.'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => vm.retry(widget.uid),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        );
      case PortfolioViewState.empty:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Nenhum ativo cadastrado ainda.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _openForm(),
                child: const Text('Adicionar primeiro ativo'),
              ),
            ],
          ),
        );
      case PortfolioViewState.success:
        return ListView.builder(
          itemCount: vm.items.length,
          itemBuilder: (context, index) {
            final item = vm.items[index];
            return ListTile(
              title: Text('${item.ticker} • ${item.assetType}'),
              subtitle: Text(
                'Qtd: ${item.quantity} | PM: R\$ ${item.averagePrice.toStringAsFixed(2)}'
                '${item.attachmentNote != null ? ' | ${item.attachmentNote}' : ''}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _openForm(existing: item),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => vm.deletePosition(widget.uid, item.id),
                  ),
                ],
              ),
            );
          },
        );
    }
  }
}

class _QuoteBar extends StatelessWidget {
  final PortfolioViewModel viewModel;

  const _QuoteBar({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (viewModel.isLoadingQuote)
            const Text('Consultando USD-BRL...')
          else if (viewModel.quote != null)
            Text(
              'USD-BRL: R\$ ${viewModel.quote!.bid.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            )
          else
            Text(viewModel.quoteError ?? 'Cotação não carregada'),
          TextButton(
            onPressed: viewModel.refreshQuote,
            child: const Text('Atualizar'),
          ),
        ],
      ),
    );
  }
}