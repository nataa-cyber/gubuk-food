class CategoryModel {
  final int id;
  final String name;
  final String slug;
  final String icon;
  final int totalMenus;

  CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.icon = 'food',
    this.totalMenus = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      icon: json['icon'] ?? 'food',
      totalMenus: json['total_menus'] is int
          ? json['total_menus']
          : int.tryParse(json['total_menus']?.toString() ?? '0') ?? 0,
    );
  }
}
