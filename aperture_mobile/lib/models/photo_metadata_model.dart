class PhotoMetadataModel {
  final String? aperture;
  final String? model;
  final String? lensModel;
  final String? focalLength;
  final int? iso;
  final String? exposureTime;

  const PhotoMetadataModel({
    this.aperture,
    this.model,
    this.lensModel,
    this.focalLength,
    this.iso,
    this.exposureTime,
  });

  factory PhotoMetadataModel.fromJson(Map<String, dynamic> json) {
    return PhotoMetadataModel(
      aperture: json['aperture']?.toString(),
      model: json['model']?.toString(),
      lensModel: json['lens_model']?.toString(),
      focalLength: json['focal_length']?.toString(),
      iso: (json['iso'] as num?)?.toInt(),
      exposureTime: json['exposure_time']?.toString(),
    );
  }
}
