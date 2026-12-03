import 'package:flutter/material.dart';

import '../../attachment/attachment_service.dart';
import '../model/asset_position.dart';

class AssetFormPage extends StatefulWidget {
  final String ownerId;
  final AssetPosition? initialPosition;
  final AttachmentService attachmentService;

  const AssetFormPage({
    super.key,
    required this.ownerId,
    this.initialPosition,
    required this.attachmentService,
  });

  @override
  State<AssetFormPage> createState() => _AssetFormPageState();
}

class _AssetFormPageState extends State<AssetFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tickerController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;
  late String _assetType;
  String? _attachmentLabel;
  String? _feedbackMessage;
  bool _showSettingsShortcut = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initialPosition;
    _tickerController = TextEditingController(text: p?.ticker ?? '');
    _quantityController = TextEditingController(
      text: p != null ? p.quantity.toString() : '',
    );
    _priceController = TextEditingController(
      text: p != null ? p.averagePrice.toString() : '',
    );
    _assetType = p?.assetType ?? 'FII';
    _attachmentLabel = p?.attachmentNote;
  }

  @override
  void dispose() {
    _tickerController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _selectAttachment({required bool fromCamera}) async {
    final result = await widget.attachmentService.pickReceiptImage(
      fromCamera: fromCamera,
    );
    if (!mounted) return;

    setState(() {
      _feedbackMessage = result.message;
      _showSettingsShortcut =
          result.status == AttachmentSelectionStatus.permissionDenied;
      if (result.status == AttachmentSelectionStatus.selected) {
        _attachmentLabel = result.label;
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final quantity = double.parse(
      _quantityController.text.replaceAll(',', '.'),
    );
    final price = double.parse(_priceController.text.replaceAll(',', '.'));

    final position = AssetPosition(
      id: widget.initialPosition?.id ?? '',
      ownerId: widget.ownerId,
      ticker: _tickerController.text.trim().toUpperCase(),
      assetType: _assetType,
      quantity: quantity,
      averagePrice: price,
      attachmentNote: _attachmentLabel,
    );

    Navigator.of(context).pop(position);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialPosition != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Editar ativo' : 'Novo ativo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _tickerController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Ticker (ex.: MXRF11, TAEE3)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Informe o ticker';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _assetType,
                decoration: const InputDecoration(
                  labelText: 'Classe',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'FII', child: Text('FII')),
                  DropdownMenuItem(value: 'Ação', child: Text('Ação')),
                  DropdownMenuItem(value: 'ETF', child: Text('ETF')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _assetType = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Quantidade',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final parsed = double.tryParse(
                    (v ?? '').replaceAll(',', '.'),
                  );
                  if (parsed == null || parsed <= 0) {
                    return 'Quantidade deve ser maior que zero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Preço médio (R\$)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final parsed = double.tryParse(
                    (v ?? '').replaceAll(',', '.'),
                  );
                  if (parsed == null || parsed < 0) {
                    return 'Informe um preço médio válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _selectAttachment(fromCamera: false),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeria'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _selectAttachment(fromCamera: true),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Câmera'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _attachmentLabel != null
                    ? 'Anexo selecionado: $_attachmentLabel'
                    : 'Sem comprovante anexado (opcional)',
              ),
              if (_feedbackMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _feedbackMessage!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
              if (_showSettingsShortcut)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: widget.attachmentService.openAppSettingsScreen,
                    child: const Text('Abrir configurações do aparelho'),
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Salvar ativo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
