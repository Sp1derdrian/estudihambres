import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: const EstudiHambresApp(),
    ),
  );
}

class EstudiHambresApp extends StatelessWidget {
  const EstudiHambresApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EstudiHambres',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF9800),
          primary: const Color(0xFFFF9800),
          secondary: const Color(0xFFF57C00),
          tertiary: const Color(0xFFE65100),
          background: const Color(0xFFF8F9FA), // Gris muy claro para minimalismo
          surfaceTint: Colors.transparent, // Quita el tinte de Material 3 en las cards
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        fontFamily: 'Roboto',
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

// ==========================================
// 1. MODELS
// ==========================================

class FoodItem {
  final String id;
  final String name;
  final String restaurant;
  final double originalPrice;
  final double discountedPrice;
  final String timeLeft;
  final String imageUrl;
  final String description;
  final String category;
  final double rating;

  FoodItem({required this.id, required this.name, required this.restaurant, required this.originalPrice, required this.discountedPrice, required this.timeLeft, required this.imageUrl, required this.description, required this.category, this.rating = 4.5});
}

class Promo {
  final String imageUrl;
  final String title;
  Promo({required this.imageUrl, required this.title});
}

class CartItem {
  final FoodItem food;
  int quantity;
  CartItem({required this.food, this.quantity = 1});
}

// ==========================================
// 2. PROVIDER (Estado)
// ==========================================

class AppState extends ChangeNotifier {
  String _selectedCategory = 'Todo';
  String get selectedCategory => _selectedCategory;

  final List<CartItem> _cart = [];
  List<CartItem> get cart => _cart;
  double get cartTotal => _cart.fold(0, (sum, item) => sum + (item.food.discountedPrice * item.quantity));

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void addToCart(FoodItem food) {
    var existingItem = _cart.indexWhere((item) => item.food.id == food.id);
    if (existingItem >= 0) {
      _cart[existingItem].quantity++;
    } else {
      _cart.add(CartItem(food: food));
    }
    notifyListeners();
  }

  void removeFromCart(String id) {
    _cart.removeWhere((item) => item.food.id == id);
    notifyListeners();
  }

  void updateQuantity(String id, int delta) {
    var item = _cart.firstWhere((item) => item.food.id == id);
    item.quantity += delta;
    if (item.quantity <= 0) _cart.remove(item);
    notifyListeners();
  }

  // MOCK DATA
  List<String> get categories => ['Todo', 'Pizzas', 'Hamburguesas', 'Saludable', 'Postres', 'Bebidas'];
  
  List<Promo> get promos => [
    Promo(imageUrl: 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80', title: '¡Rescata una cena!'),
    Promo(imageUrl: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80', title: 'Mitad de precio'),
  ];

  List<FoodItem> get availableFoods {
    var all = [
      FoodItem(id: '1', name: 'Pizza Pepperoni (3 rebanadas)', restaurant: 'Pizzería La Central', originalPrice: 45.0, discountedPrice: 15.0, timeLeft: '30 min', imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?ixlib=rb-1.2.1&auto=format&fit=crop&w=600&q=80', description: 'Últimas rebanadas horneadas hace 2 horas.', category: 'Pizzas', rating: 4.8),
      FoodItem(id: '2', name: 'Combo Burger Clásica', restaurant: 'Burger Factory', originalPrice: 120.0, discountedPrice: 50.0, timeLeft: '45 min', imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?ixlib=rb-1.2.1&auto=format&fit=crop&w=600&q=80', description: 'Excedente del turno matutino. Incluye papas.', category: 'Hamburguesas', rating: 4.5),
      FoodItem(id: '3', name: 'Ensalada César con Pollo', restaurant: 'Green Bowl', originalPrice: 90.0, discountedPrice: 40.0, timeLeft: '15 min', imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?ixlib=rb-1.2.1&auto=format&fit=crop&w=600&q=80', description: 'Preparada hoy, lista para llevar.', category: 'Saludable', rating: 4.9),
      FoodItem(id: '4', name: 'Donas Glaseadas (Paquete de 4)', restaurant: 'Sweet Treats', originalPrice: 60.0, discountedPrice: 20.0, timeLeft: '1 hr', imageUrl: 'https://images.unsplash.com/photo-1551024601-bec78aea704b?ixlib=rb-1.2.1&auto=format&fit=crop&w=600&q=80', description: 'Donas del día que no se vendieron.', category: 'Postres', rating: 4.7),
    ];
    if (_selectedCategory == 'Todo') return all;
    return all.where((f) => f.category == _selectedCategory).toList();
  }
}

// ==========================================
// 3. MAIN NAVIGATION (Bottom Bar Moderno)
// ==========================================

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final List<Widget> _screens = [const HomeScreen(), const CartScreen(), const ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<AppState>().cart.length;

    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.white,
        elevation: 10,
        indicatorColor: Theme.of(context).colorScheme.primaryContainer,
        destinations: [
          const NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explorar'),
          NavigationDestination(
            icon: Badge(isLabelVisible: cartCount > 0, label: Text('$cartCount'), child: const Icon(Icons.shopping_bag_outlined)),
            selectedIcon: Badge(isLabelVisible: cartCount > 0, label: Text('$cartCount'), child: const Icon(Icons.shopping_bag)),
            label: 'Carrito',
          ),
          const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

// ==========================================
// 4. SCREENS
// ==========================================

// --- HOME SCREEN ---
class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header y Buscador
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Ubicación actual', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                            const Row(
                              children: [
                                Text('Campus Universitario', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Icon(Icons.keyboard_arrow_down, color: Colors.orange)
                              ],
                            ),
                          ],
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.orange[100],
                          child: const Icon(Icons.notifications_outlined, color: Colors.orange),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Buscador Moderno
                    Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))]),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: '¿Qué vas a rescatar hoy?',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          prefixIcon: const Icon(Icons.search, color: Colors.grey),
                          suffixIcon: const Icon(Icons.tune, color: Colors.orange),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Carrusel de Promos
            const SliverToBoxAdapter(child: PromoCarousel()),
            // Categorías
            SliverToBoxAdapter(
              child: SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: state.categories.length,
                  itemBuilder: (context, index) {
                    final cat = state.categories[index];
                    final isSelected = state.selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(cat, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                        selected: isSelected,
                        onSelected: (_) => state.setCategory(cat),
                        backgroundColor: Colors.white,
                        selectedColor: Theme.of(context).colorScheme.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? Colors.transparent : Colors.grey[300]!)),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
            // Lista de Platillos (Grid)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ModernFoodCard(food: state.availableFoods[index]),
                  childCount: state.availableFoods.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
          ],
        ),
      ),
    );
  }
}

// --- ITEM DETAIL SCREEN ---
class ItemDetailScreen extends StatelessWidget {
  final FoodItem food;
  const ItemDetailScreen({Key? key, required this.food}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.8),
                child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'image_${food.id}',
                child: Image.network(food.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.grey[200])),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          children: [
                            const Icon(Icons.timer_outlined, color: Colors.red, size: 16),
                            const SizedBox(width: 4),
                            Text('Expira en ${food.timeLeft}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Text('${food.rating}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(food.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, height: 1.2)),
                  const SizedBox(height: 8),
                  Text(food.restaurant, style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 24),
                  const Text('Descripción', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(food.description, style: TextStyle(fontSize: 15, color: Colors.grey[600], height: 1.5)),
                  const SizedBox(height: 100), // Espacio para el botón inferior
                ],
              ),
            ),
          )
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -10))]),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('\$${food.originalPrice}', style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey, fontSize: 14)),
                  Text('\$${food.discountedPrice}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Agregar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                onPressed: () {
                  context.read<AppState>().addToCart(food);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('¡Agregado al carrito!'), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), backgroundColor: Colors.black87));
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}

// --- CART SCREEN ---
class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Orden', style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.transparent, elevation: 0, centerTitle: true),
      body: state.cart.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 100, color: Colors.grey[300]),
                  const SizedBox(height: 20),
                  Text('Tu carrito está vacío', style: TextStyle(fontSize: 20, color: Colors.grey[600], fontWeight: FontWeight.bold)),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    itemCount: state.cart.length,
                    itemBuilder: (context, index) {
                      final item = state.cart[index];
                      return CartItemCard(item: item);
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(30)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))]),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Subtotal', style: TextStyle(color: Colors.grey[600], fontSize: 16)), Text('\$${state.cartTotal}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))]),
                        const SizedBox(height: 10),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Tarifa de servicio', style: TextStyle(color: Colors.grey[600], fontSize: 16)), const Text('\$5.0', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))]),
                        const Padding(padding: EdgeInsets.symmetric(vertical: 15), child: Divider(height: 1)),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text('\$${state.cartTotal + 5.0}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary))]),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0),
                            onPressed: () {},
                            child: const Text('Confirmar Pedido', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
    );
  }
}

// --- PROFILE SCREEN ---
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, actions: [IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {})]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Center(
              child: Column(
                children: [
                  CircleAvatar(radius: 50, backgroundImage: NetworkImage('https://images.unsplash.com/photo-1577369117918-7e3785e39cb7?q=80&w=1170&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D')),
                  SizedBox(height: 16),
                  Text('Esponja Hambreada', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('esponja.hambreada@gmail.', style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 40),
            _buildProfileOption(context, Icons.receipt_long_outlined, 'Mis Pedidos'),
            _buildProfileOption(context, Icons.payment_outlined, 'Métodos de Pago'),
            _buildProfileOption(context, Icons.location_on_outlined, 'Direcciones Guardadas'),
            _buildProfileOption(context, Icons.favorite_border, 'Restaurantes Favoritos'),
            _buildProfileOption(context, Icons.help_outline, 'Ayuda y Soporte'),
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red, fontSize: 16)),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(BuildContext context, IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 2))]),
      child: ListTile(
        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Colors.orange)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {},
      ),
    );
  }
}

// ==========================================
// 5. WIDGETS COMPONENTES
// ==========================================

class ModernFoodCard extends StatelessWidget {
  final FoodItem food;
  const ModernFoodCard({Key? key, required this.food}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ItemDetailScreen(food: food))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'image_${food.id}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: Image.network(food.imageUrl, height: 180, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(height: 180, color: Colors.grey[200])),
                  ),
                ),
                Positioned(
                  top: 15, right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
                    child: Row(children: [const Icon(Icons.timer_outlined, size: 16, color: Colors.red), const SizedBox(width: 4), Text(food.timeLeft, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))]),
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(food.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(food.restaurant, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('\$${food.originalPrice}', style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey, fontSize: 12)),
                      Text('\$${food.discountedPrice}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class PromoCarousel extends StatelessWidget {
  const PromoCarousel({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final promos = context.watch<AppState>().promos;
    return SizedBox(
      height: 160,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.9),
        itemCount: promos.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: DecorationImage(image: NetworkImage(promos[index].imageUrl), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.3), BlendMode.darken)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(promos[index].title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, shadows: [Shadow(color: Colors.black54, blurRadius: 10)])),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class CartItemCard extends StatelessWidget {
  final CartItem item;
  const CartItemCard({Key? key, required this.item}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 2))]),
      child: Row(
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.network(item.food.imageUrl, width: 80, height: 80, fit: BoxFit.cover)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.food.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 5),
                Text('\$${item.food.discountedPrice}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(icon: Icon(Icons.remove_circle_outline, color: Colors.grey[400]), onPressed: () => context.read<AppState>().updateQuantity(item.food.id, -1)),
              Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(icon: Icon(Icons.add_circle_outline, color: Theme.of(context).colorScheme.primary), onPressed: () => context.read<AppState>().updateQuantity(item.food.id, 1)),
            ],
          )
        ],
      ),
    );
  }
}