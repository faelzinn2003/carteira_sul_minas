import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/errors/app_failure.dart';

enum AttachmentSelectionStatus {
  selected,
  cancelled,
  permissionDenied,
}

class AttachmentResult {
  final AttachmentSelectionStatus status;
  final String? label;
  final String? message;

  const AttachmentResult({
    required this.status,
    this.label,
    this.message,
  });
}

class AttachmentService {
  final ImagePicker _picker;

  AttachmentService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  Future<AttachmentResult> pickReceiptImage({required bool fromCamera}) async {
    try {
      final Permission permission =
          fromCamera ? Permission.camera : Permission.photos;
      var status = await permission.status;

      if (status.isDenied || status.isRestricted) {
        status = await permission.request();
      }

      if (status.isPermanentlyDenied || status.isDenied) {
        return const AttachmentResult(
          status: AttachmentSelectionStatus.permissionDenied,
          message:
              'Permissão negada. Você pode salvar sem comprovante ou abrir os ajustes do aparelho.',
        );
      }

      final XFile? file = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1280,
      );

      if (file == null) {
        return const AttachmentResult(
          status: AttachmentSelectionStatus.cancelled,
          message: 'Seleção cancelada. Nenhuma foto foi anexada.',
        );
      }

      final safeLabel =
          'Comprovante_${DateTime.now().millisecondsSinceEpoch}.jpg';

      return AttachmentResult(
        status: AttachmentSelectionStatus.selected,
        label: safeLabel,
      );
    } catch (_) {
      throw const AppFailure(
        kind: FailureKind.permission,
        userMessage:
            'Recurso de imagem indisponível no momento. Você pode continuar sem foto.',
      );
    }
  }

  Future<void> openAppSettingsScreen() async {
    await openAppSettings();
  }
}