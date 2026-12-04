import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/app_theme.dart';
import '../../models/item.dart';
import '../../models/category.dart';
import '../../services/item_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AddItemScreen extends StatefulWidget {
  final String initialType;

  const AddItemScreen({
    super.key,
    this.initialType = 'LOST',
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _type;
  int _selectedCategoryId = 1;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _areaController = TextEditingController();
  final _dateController = TextEditingController();

  XFile? _selectedImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _dateController.text = DateTime.now().toString().split(' ')[0];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _areaController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _selectedImage = picked);
    }
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: AppTheme.primaryColor),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dateController.text = picked.toString().split(' ')[0];
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final category = ItemCategory.getById(_selectedCategoryId);
      final newItem = Item(
        type: _type,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        categoryId: _selectedCategoryId,
        categoryName: category.name,
        dateOccurred: _dateController.text.trim(),
        area: _areaController.text.trim(),
      );

      final created = await ItemService.createItem(newItem);

      if (_selectedImage != null && created.id != null) {
        await ItemService.uploadItemPhoto(created.id!, _selectedImage!.path);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Annonce publiée avec succès !'),
            backgroundColor: AppTheme.primaryColor,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Publier une annonce'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sélecteur Type (Perdu / Trouvé)
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _type = 'LOST'),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: _type == 'LOST' ? const Color(0xFFE53935) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _type == 'LOST' ? const Color(0xFFE53935) : AppTheme.dividerColor,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off, color: _type == 'LOST' ? Colors.white : AppTheme.textSecondary),
                              const SizedBox(width: 8),
                              Text(
                                'OBJET PERDU',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _type == 'LOST' ? Colors.white : AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _type = 'FOUND'),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: _type == 'FOUND' ? AppTheme.primaryColor : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _type == 'FOUND' ? AppTheme.primaryColor : AppTheme.dividerColor,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle, color: _type == 'FOUND' ? Colors.white : AppTheme.textSecondary),
                              const SizedBox(width: 8),
                              Text(
                                'OBJET TROUVÉ',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _type == 'FOUND' ? Colors.white : AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Titre
                CustomTextField(
                  controller: _titleController,
                  label: 'Titre de l\'objet',
                  hint: 'ex: Trousseau de clés, iPhone 13...',
                  prefixIcon: Icons.title,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Saisissez le titre de l\'objet';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Catégorie
                const Text(
                  'Catégorie',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedCategoryId,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category_outlined, size: 20),
                  ),
                  items: ItemCategory.defaultCategories.map((cat) {
                    return DropdownMenuItem<int>(
                      value: cat.id,
                      child: Row(
                        children: [
                          Icon(cat.icon, size: 18, color: AppTheme.primaryColor),
                          const SizedBox(width: 8),
                          Text(cat.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategoryId = val);
                  },
                ),
                const SizedBox(height: 16),

                // Zone / Lieu
                CustomTextField(
                  controller: _areaController,
                  label: 'Lieu / Zone approximative',
                  hint: 'ex: Métro Passage, Parc du Belvédère...',
                  prefixIcon: Icons.location_on_outlined,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Saisissez la zone ou le lieu';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Date
                CustomTextField(
                  controller: _dateController,
                  label: 'Date de l\'événement',
                  prefixIcon: Icons.calendar_today_outlined,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.date_range),
                    onPressed: _selectDate,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Sélectionnez la date';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Description
                CustomTextField(
                  controller: _descriptionController,
                  label: 'Description détaillée',
                  hint: 'Précisez la couleur, la marque, l\'état ou tout détail permettant de l\'identifier...',
                  prefixIcon: Icons.notes,
                  maxLines: 4,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Saisissez une description';
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Photo (optionnel)
                const Text(
                  'Photo de l\'objet',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.dividerColor, width: 1.5),
                    ),
                    child: _selectedImage != null
                        ? Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle, color: AppTheme.primaryColor),
                                const SizedBox(width: 8),
                                Text(
                                  _selectedImage!.name,
                                  style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined, size: 36, color: AppTheme.primaryColor),
                              SizedBox(height: 8),
                              Text('Ajouter une photo (JPG, PNG)', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 28),

                // Bouton Publier
                CustomButton(
                  text: 'Publier l\'annonce',
                  isLoading: _isLoading,
                  onPressed: _handleSubmit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
