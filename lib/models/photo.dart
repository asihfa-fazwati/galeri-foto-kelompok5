class Photo {
  int id;
  String title;
  String? description;
  String imageUrl;  // URL gambar untuk ditampilkan di halaman
  String imagePath; // path file di storage untuk keperluan hapus
  DateTime createdAt;

  Photo({
    required this.id,
    required this.title,
    this.description,
    required this.imageUrl,
    required this.imagePath,
    required this.createdAt,
  });
}