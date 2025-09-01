part of 'activo_update_cubit.dart';

enum ActivoUpdateStatus { 
  initial, 
  uploading, 
  uploaded, 
  uploadError,
  saving, 
  saved, 
  saveError 
}

class ActivoUpdateState extends Equatable {
  final ActivoUpdateStatus status;
  final ActivoPatch? updateForm;
  final String? uploadedImagePath;
  final double? uploadProgress;
  final String? error;

  const ActivoUpdateState({
    this.status = ActivoUpdateStatus.initial,
    this.updateForm,
    this.uploadedImagePath,
    this.uploadProgress,
    this.error,
  });

  ActivoUpdateState copyWith({
    ActivoUpdateStatus? status,
    ActivoPatch? updateForm,
    String? uploadedImagePath,
    double? uploadProgress,
    String? error,
  }) {
    return ActivoUpdateState(
      status: status ?? this.status,
      updateForm: updateForm ?? this.updateForm,
      uploadedImagePath: uploadedImagePath ?? this.uploadedImagePath,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      error: error ?? this.error,
    );
  }

  bool get hasChanges => updateForm != null && updateForm!.urlImg != null;

  @override
  List<Object?> get props => [
        status,
        updateForm,
        uploadedImagePath,
        uploadProgress,
        error,
      ];
}