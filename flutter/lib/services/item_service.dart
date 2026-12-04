import '../models/item.dart';
import 'api_service.dart';

class ItemService {
  // Liste locale utilisée en secours uniquement si le serveur/BDD est inaccessible
  static final List<Item> _localFallbackItems = [];

  static Future<List<Item>> getItems({
    String? keyword,
    String? type,
    int? categoryId,
    String? area,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (keyword != null && keyword.isNotEmpty) queryParams['keyword'] = keyword;
      if (type != null && type.isNotEmpty) queryParams['type'] = type;
      if (categoryId != null && categoryId > 0) queryParams['categoryId'] = categoryId.toString();
      if (area != null && area.isNotEmpty) queryParams['area'] = area;

      final res = await ApiService.get('/items', queryParams: queryParams);
      if (res is Map<String, dynamic> && res.containsKey('items')) {
        final List list = res['items'];
        return list.map((e) => Item.fromJson(e)).toList();
      }
    } catch (_) {
      // Ignorer et basculer sur les données locales si le serveur est indisponible
    }

    // Filtrage local de secours
    return _localFallbackItems.where((item) {
      if (type != null && type.isNotEmpty && item.type.toUpperCase() != type.toUpperCase()) {
        return false;
      }
      if (categoryId != null && categoryId > 0 && item.categoryId != categoryId) {
        return false;
      }
      if (area != null && area.isNotEmpty && !item.area.toLowerCase().contains(area.toLowerCase())) {
        return false;
      }
      if (keyword != null && keyword.isNotEmpty) {
        final kw = keyword.toLowerCase();
        final matchTitle = item.title.toLowerCase().contains(kw);
        final matchDesc = item.description.toLowerCase().contains(kw);
        final matchArea = item.area.toLowerCase().contains(kw);
        if (!matchTitle && !matchDesc && !matchArea) return false;
      }
      return true;
    }).toList();
  }

  static Future<Item> createItem(Item item) async {
    final userEmail = await ApiService.getUserEmail();
    final userFullName = await ApiService.getUserName();

    try {
      final res = await ApiService.post('/items', item.toJson());
      if (res is Map<String, dynamic> && res.containsKey('id')) {
        return Item.fromJson(res);
      }
    } catch (e) {
      // Si la requête au serveur échoue, on conserve en local
    }

    final newItem = Item(
      id: DateTime.now().millisecondsSinceEpoch,
      type: item.type,
      title: item.title,
      description: item.description,
      categoryId: item.categoryId,
      categoryName: item.categoryName,
      dateOccurred: item.dateOccurred,
      area: item.area,
      imageUrl: item.imageUrl,
      status: 'ACTIVE',
      userEmail: userEmail ?? 'moi@findit.tn',
      userFullName: userFullName ?? 'Moi',
    );
    _localFallbackItems.insert(0, newItem);
    return newItem;
  }

  static Future<void> uploadItemPhoto(int itemId, String filePath) async {
    try {
      await ApiService.uploadFile('/items/$itemId/photo', filePath);
    } catch (_) {}
  }

  static Future<void> deleteItem(int itemId) async {
    try {
      await ApiService.delete('/items/$itemId');
    } catch (_) {}
    _localFallbackItems.removeWhere((i) => i.id == itemId);
  }

  static Future<void> closeItem(int itemId) async {
    try {
      await ApiService.put('/items/$itemId/close', {});
    } catch (_) {}

    final index = _localFallbackItems.indexWhere((i) => i.id == itemId);
    if (index != -1) {
      final old = _localFallbackItems[index];
      _localFallbackItems[index] = Item(
        id: old.id,
        type: old.type,
        title: old.title,
        description: old.description,
        categoryId: old.categoryId,
        categoryName: old.categoryName,
        dateOccurred: old.dateOccurred,
        area: old.area,
        imageUrl: old.imageUrl,
        status: 'CLOSED',
        userEmail: old.userEmail,
        userFullName: old.userFullName,
      );
    }
  }
}
