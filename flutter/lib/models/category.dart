import 'package:flutter/material.dart';

class ItemCategory {
  final int id;
  final String name;
  final IconData icon;

  const ItemCategory({
    required this.id,
    required this.name,
    required this.icon,
  });

  static const List<ItemCategory> defaultCategories = [
    ItemCategory(id: 1, name: 'High-Tech', icon: Icons.devices),
    ItemCategory(id: 2, name: 'Documents', icon: Icons.description),
    ItemCategory(id: 3, name: 'Clés', icon: Icons.key),
    ItemCategory(id: 4, name: 'Sacs & Portefeuilles', icon: Icons.work),
    ItemCategory(id: 5, name: 'Bijoux & Montres', icon: Icons.watch),
    ItemCategory(id: 6, name: 'Vêtements', icon: Icons.checkroom),
    ItemCategory(id: 7, name: 'Animaux', icon: Icons.pets),
    ItemCategory(id: 8, name: 'Autre', icon: Icons.more_horiz),
  ];

  static ItemCategory getById(int id) {
    return defaultCategories.firstWhere(
      (c) => c.id == id,
      orElse: () => const ItemCategory(id: 8, name: 'Autre', icon: Icons.category),
    );
  }
}
