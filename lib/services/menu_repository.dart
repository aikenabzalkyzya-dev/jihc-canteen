import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/menu_item.dart';
import 'auth_service.dart';
import 'base_repository.dart';
import 'firestore_service.dart';

class MenuRepository extends BaseRepository {
  MenuRepository({FirestoreService? firestore})
    : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  // Static dynamic mock storage for Demo Mode
  static final List<MenuItemModel> _mockItems = [
    const MenuItemModel(
      id: 'b1',
      category: 'breakfast',
      title: 'Healthy Oatmeal with Berries',
      description:
          'Fresh rolled oats cooked in almond milk, topped with organic blueberries, honey, and chia seeds.',
      price: 650,
      imageUrl:
          'https://images.unsplash.com/photo-1517881917430-e70dfb3610aa?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'b2',
      category: 'breakfast',
      title: 'Scrambled Eggs & Avocado Toast',
      description:
          'Two fluffy organic scrambled eggs served on whole-grain sourdough toast with sliced fresh avocado.',
      price: 850,
      imageUrl:
          'https://images.unsplash.com/photo-1525351484163-7529414344d8?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'b3',
      category: 'breakfast',
      title: 'Futuristic Protein Pancakes',
      description:
          'Three high-protein pancakes served with pure maple syrup and fresh banana slices.',
      price: 750,
      imageUrl:
          'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'b4',
      category: 'breakfast',
      title: 'Syrniki with Sour Cream',
      description:
          'Warm cottage-cheese pancakes served with sour cream and berry jam.',
      price: 900,
      imageUrl:
          'https://images.unsplash.com/photo-1588165171080-c89acfa5ee83?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'b5',
      category: 'breakfast',
      title: 'Millet Porridge with Apple',
      description:
          'Creamy millet porridge with sliced apple, cinnamon, and a little honey.',
      price: 700,
      imageUrl:
          'https://images.unsplash.com/photo-1497888329096-51c27beff665?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'l1',
      category: 'lunch',
      title: 'Creamy Chicken Alfredo Pasta',
      description:
          'Fettuccine tossed in a rich, velvety Parmesan cream sauce, topped with grilled chicken breast and parsley.',
      price: 1600,
      imageUrl:
          'https://images.unsplash.com/photo-1645112411341-6c4fd023714a?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'l2',
      category: 'lunch',
      title: 'Beef Goulash with Rice',
      description:
          'Tender slow-cooked beef chunks in a savory paprika sauce, served with hot jasmine rice.',
      price: 1800,
      imageUrl:
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'l3',
      category: 'lunch',
      title: 'Golden Lentil Soup',
      description:
          'Traditional healthy red lentil soup cooked with herbs and served with garlic croutons.',
      price: 1000,
      imageUrl:
          'https://images.unsplash.com/photo-1547592165-e1d17fed6006?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'l4',
      category: 'lunch',
      title: 'Chicken Plov Bowl',
      description:
          'Steamed rice with tender chicken, carrots, onion, and mild spices.',
      price: 1500,
      imageUrl:
          'https://images.unsplash.com/photo-1596797038530-2c107229654b?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'l5',
      category: 'lunch',
      title: 'Lagman Noodle Soup',
      description:
          'Hand-pulled noodles in rich broth with beef, bell pepper, and vegetables.',
      price: 1700,
      imageUrl:
          'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'd1',
      category: 'dinner',
      title: 'Baked Salmon with Steamed Broccoli',
      description:
          'Fresh Atlantic salmon fillet baked with lemon and dill, served alongside fresh steamed broccoli.',
      price: 2500,
      imageUrl:
          'https://images.unsplash.com/photo-1467003909585-2f8a72700288?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'd2',
      category: 'dinner',
      title: 'Grilled Chicken Breast & Quinoa',
      description:
          'Juicy herb-marinated grilled chicken breast served with organic quinoa and a lemon wedge.',
      price: 1500,
      imageUrl:
          'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'd3',
      category: 'dinner',
      title: 'Wild Mushroom Risotto',
      description:
          'Creamy Arborio rice slowly cooked with wild mushrooms, white truffle oil, and aged Parmesan.',
      price: 1700,
      imageUrl:
          'https://images.unsplash.com/photo-1476124369491-e7addf5db371?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'd4',
      category: 'dinner',
      title: 'Chicken Cutlet with Mashed Potato',
      description:
          'Juicy chicken cutlet with creamy mashed potato and fresh cucumber salad.',
      price: 1400,
      imageUrl:
          'https://images.unsplash.com/photo-1544025162-d76694265947?q=80&w=200',
    ),
    const MenuItemModel(
      id: 'd5',
      category: 'dinner',
      title: 'Vegetable Pilaf Plate',
      description:
          'Light rice pilaf with chickpeas, carrots, greens, and roasted vegetables.',
      price: 1200,
      imageUrl:
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?q=80&w=200',
    ),
  ];

  static final StreamController<void> _mockChangeNotifier =
      StreamController<void>.broadcast();

  Stream<List<MenuItemModel>> streamByCategory(String category) {
    if (AuthService.useMock) {
      late StreamController<List<MenuItemModel>> controller;
      StreamSubscription? sub;
      controller = StreamController<List<MenuItemModel>>(
        onListen: () {
          controller.add(
            _mockItems.where((x) => x.category == category).toList(),
          );
          sub = _mockChangeNotifier.stream.listen((_) {
            if (!controller.isClosed) {
              controller.add(
                _mockItems.where((x) => x.category == category).toList(),
              );
            }
          });
        },
        onCancel: () {
          sub?.cancel();
          controller.close();
        },
      );
      return controller.stream;
    }

    return guardStream(
      _firestore
          .mealMenus()
          .where('category', isEqualTo: category)
          .snapshots()
          .map((snap) {
            final items = snap.docs.map((d) => d.data()).toList();
            if (items.isEmpty) {
              items.addAll(_mockItems.where((x) => x.category == category));
            }
            items.sort(
              (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
            );
            return List<MenuItemModel>.unmodifiable(items);
          }),
      operation: 'stream menu by category',
    );
  }

  Future<void> create(MenuItemModel item) async {
    if (AuthService.useMock) {
      final newItem = MenuItemModel(
        id: item.id.isEmpty
            ? DateTime.now().millisecondsSinceEpoch.toString()
            : item.id,
        category: item.category,
        title: item.title,
        description: item.description,
        price: item.price,
        imageUrl: item.imageUrl,
      );
      _mockItems.add(newItem);
      _mockChangeNotifier.add(null);
      return;
    }

    await guardFuture(
      _firestore.mealMenus().add(item),
      operation: 'create menu item',
    );
  }

  Future<void> update(MenuItemModel item) async {
    if (AuthService.useMock) {
      final idx = _mockItems.indexWhere((x) => x.id == item.id);
      if (idx != -1) {
        _mockItems[idx] = item;
        _mockChangeNotifier.add(null);
      }
      return;
    }

    await guardFuture(
      _firestore.mealMenus().doc(item.id).set(item, SetOptions(merge: true)),
      operation: 'update menu item',
    );
  }

  Future<void> delete(String id) async {
    if (AuthService.useMock) {
      _mockItems.removeWhere((x) => x.id == id);
      _mockChangeNotifier.add(null);
      return;
    }

    await guardFuture(
      _firestore.mealMenus().doc(id).delete(),
      operation: 'delete menu item',
    );
  }
}
