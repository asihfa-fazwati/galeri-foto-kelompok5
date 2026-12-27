import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/photo.dart';

class PhotoService {
  static const String _tableName = 'photos';
  static const String _bucketName = 'photos';

  final SupabaseClient? _customClient;

  PhotoService({SupabaseClient? client}) : _customClient = client;

  SupabaseClient get _client => _customClient ?? Supabase.instance.client;

  Photo _fromMap(Map<String, dynamic> map) {
    return Photo(
      id: (map['id'] as num).toInt(),
      title: map['title'] as String,
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String,
      imagePath: map['image_path'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  String _getFileExtension(String fileName) {
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == fileName.length - 1) {
      return 'jpg';
    }
    return fileName.substring(dotIndex + 1).toLowerCase();
  }

  String _getContentType(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }

  Future<({String path, String url})> _uploadImage(XFile image) async {
    final bytes = await image.readAsBytes();
    final ext = _getFileExtension(image.name);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    final filePath = 'uploads/$fileName';

    await _client.storage.from(_bucketName).uploadBinary(
      filePath,
      bytes,
      fileOptions: FileOptions(
        contentType: _getContentType(ext),
        upsert: false,
      ),
    );

    final publicUrl = _client.storage.from(_bucketName).getPublicUrl(filePath);
    return (path: filePath, url: publicUrl);
  }

  /// Mendengarkan perubahan data foto secara realtime dari tabel `photos`.
  Stream<List<Photo>> streamPhotos() {
    return _client
        .from(_tableName)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(_fromMap).toList());
  }

  /// Mengambil daftar foto, dengan opsi pencarian berdasarkan judul.
  Future<List<Photo>> getPhotos({String? keyword}) async {
    final trimmed = keyword?.trim();
    final List<Map<String, dynamic>> rows;

    if (trimmed != null && trimmed.isNotEmpty) {
      rows = await _client
          .from(_tableName)
          .select()
          .ilike('title', '%$trimmed%')
          .order('created_at', ascending: false);
    } else {
      rows = await _client
          .from(_tableName)
          .select()
          .order('created_at', ascending: false);
    }

    return rows.map(_fromMap).toList();
  }

  /// Mengunggah gambar ke Storage bucket `photos` lalu menyimpan metadata ke tabel `photos`.
  Future<Photo> createPhoto({
    required String title,
    String? description,
    required XFile image,
  }) async {
    final uploaded = await _uploadImage(image);
    final cleanedDesc = description?.trim();

    final inserted = await _client
        .from(_tableName)
        .insert({
          'title': title.trim(),
          'description': (cleanedDesc == null || cleanedDesc.isEmpty)
              ? null
              : cleanedDesc,
          'image_url': uploaded.url,
          'image_path': uploaded.path,
        })
        .select()
        .single();

    return _fromMap(inserted);
  }

  /// Memperbarui judul, deskripsi, dan (opsional) mengganti file foto di Storage.
  Future<Photo> updatePhoto({
    required Photo photo,
    required String title,
    String? description,
    XFile? newImage,
  }) async {
    var imageUrl = photo.imageUrl;
    var imagePath = photo.imagePath;
    final oldImagePath = photo.imagePath;

    if (newImage != null) {
      final uploaded = await _uploadImage(newImage);
      imageUrl = uploaded.url;
      imagePath = uploaded.path;
    }

    final cleanedDesc = description?.trim();

    final updated = await _client
        .from(_tableName)
        .update({
          'title': title.trim(),
          'description': (cleanedDesc == null || cleanedDesc.isEmpty)
              ? null
              : cleanedDesc,
          'image_url': imageUrl,
          'image_path': imagePath,
        })
        .eq('id', photo.id)
        .select()
        .single();

    if (newImage != null && oldImagePath.isNotEmpty) {
      await _client.storage.from(_bucketName).remove([oldImagePath]);
    }

    return _fromMap(updated);
  }

  /// Menghapus file gambar di Storage lalu menghapus baris datanya di tabel `photos`.
  Future<void> deletePhoto(Photo photo) async {
    if (photo.imagePath.isNotEmpty) {
      await _client.storage.from(_bucketName).remove([photo.imagePath]);
    }
    await _client.from(_tableName).delete().eq('id', photo.id);
  }
}