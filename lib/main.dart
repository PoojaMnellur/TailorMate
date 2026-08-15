import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://pehcbilvctkojtlcrsgv.supabase.co',
    anonKey: 'sb_publishable_BgP9781wkHcOO-usAq6SPg_h2csgRRA',
  );

  runApp(const TailorMateApp());
}

class TailorMateApp extends StatelessWidget {
  const TailorMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TailorMate',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8E5AA7),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF9FC),
      ),
      home: const TailorHomePage(),
    );
  }
}

class TailoringOrder {
  String name;
  String phone;
  String clothing;
  String chest;
  String waist;
  String length;
  String status;

  TailoringOrder({
    required this.name,
    required this.phone,
    required this.clothing,
    required this.chest,
    required this.waist,
    required this.length,
    required this.status,
  });
}

class TailorHomePage extends StatefulWidget {
  const TailorHomePage({super.key});

  @override
  State<TailorHomePage> createState() => _TailorHomePageState();
}

class _TailorHomePageState extends State<TailorHomePage> {
  int selectedTab = 0;

  final List<TailoringOrder> orders = [];

  final List<String> clothes = [
    'Shirt',
    'Pant',
    'Kurta',
    'Blouse',
    'Dress',
  ];

  String selectedClothing = 'Shirt';

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController chestController = TextEditingController();
  final TextEditingController waistController = TextEditingController();
  final TextEditingController lengthController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    chestController.dispose();
    waistController.dispose();
    lengthController.dispose();
    super.dispose();
  }

  Future<void> loadOrders() async {
    try {
      final data = await Supabase.instance.client
          .from('orders')
          .select()
          .order('id', ascending: false);

      final loadedOrders = data.map<TailoringOrder>((item) {
        return TailoringOrder(
          name: item['customer_name']?.toString() ?? '',
          phone: item['phone']?.toString() ?? '',
          clothing: item['clothing']?.toString() ?? 'Shirt',
          chest: item['chest']?.toString() ?? '',
          waist: item['waist']?.toString() ?? '',
          length: item['length']?.toString() ?? '',
          status: item['status']?.toString() ?? 'Order Received',
        );
      }).toList();

      if (mounted) {
        setState(() {
          orders.clear();
          orders.addAll(loadedOrders);
        });
      }
    } catch (error) {
      debugPrint('Error loading orders: $error');
    }
  }

  IconData clothingIcon(String clothing) {
    switch (clothing) {
      case 'Shirt':
        return Icons.checkroom;
      case 'Pant':
        return Icons.accessibility_new;
      case 'Kurta':
        return Icons.man;
      case 'Blouse':
        return Icons.woman;
      case 'Dress':
        return Icons.dry_cleaning;
      default:
        return Icons.checkroom;
    }
  }

  Future<void> addOrder() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter customer name and phone number'),
        ),
      );
      return;
    }

    try {
      await Supabase.instance.client.from('orders').insert({
        'customer_name': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'clothing': selectedClothing,
        'chest': double.tryParse(chestController.text.trim()),
        'waist': double.tryParse(waistController.text.trim()),
        'length': double.tryParse(lengthController.text.trim()),
        'status': 'Order Received',
      });

      final newOrder = TailoringOrder(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        clothing: selectedClothing,
        chest: chestController.text.trim(),
        waist: waistController.text.trim(),
        length: lengthController.text.trim(),
        status: 'Order Received',
      );

      if (mounted) {
        setState(() {
          orders.insert(0, newOrder);

          nameController.clear();
          phoneController.clear();
          chestController.clear();
          waistController.clear();
          lengthController.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Order saved successfully!'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving order: $error'),
          ),
        );
      }
    }
  }

  Future<void> updateStatus(TailoringOrder order, String status) async {
    try {
      final result = await Supabase.instance.client
          .from('orders')
          .update({'status': status})
          .eq('customer_name', order.name)
          .eq('phone', order.phone);

      setState(() {
        order.status = status;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to $status'),
        ),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating status: $error'),
        ),
      );
    }
  }

  Future<void> deleteOrder(TailoringOrder order) async {
  try {
    await Supabase.instance.client
        .from('orders')
        .delete()
        .eq('customer_name', order.name)
        .eq('phone', order.phone);

    if (!mounted) return;

    setState(() {
      orders.remove(order);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order deleted successfully'),
      ),
    );
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error deleting order: $error'),
      ),
    );
  }
}

  List<TailoringOrder> get filteredOrders {
    if (selectedTab == 0) {
      return orders;
    }

    String requiredStatus;

    switch (selectedTab) {
      case 1:
        requiredStatus = 'Order Received';
        break;
      case 2:
        requiredStatus = 'Stitching';
        break;
      case 3:
        requiredStatus = 'Ready';
        break;
      case 4:
        requiredStatus = 'Delivered';
        break;
      default:
        return orders;
    }

    return orders
        .where((order) => order.status == requiredStatus)
        .toList();
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFE8D5F2),
            Color(0xFFFFE4EF),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Text(
                '🧵',
                style: TextStyle(fontSize: 35),
              ),
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TailorMate',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D356B),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Your smart tailoring companion ✨',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF704D79),
                  ),
                ),
              ],
            ),
          ),
          const Text(
            '👗',
            style: TextStyle(fontSize: 42),
          ),
        ],
      ),
    );
  }

  Widget buildClothingSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Clothing',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 105,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: clothes.length,
            itemBuilder: (context, index) {
              final clothing = clothes[index];
              final selected = selectedClothing == clothing;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedClothing = clothing;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 100,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFE8D5F2)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFF8E5AA7)
                          : Colors.grey.shade300,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        clothingIcon(clothing),
                        size: 35,
                        color: const Color(0xFF7B4C8E),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        clothing,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildNewOrder() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 25),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Create New Order',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF51305F),
                ),
              ),
            ),
            const Text(
              '🧵✨',
              style: TextStyle(fontSize: 30),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Manage your tailoring orders easily',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),
        const Text(
          'Customer Details',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        buildTextField(
          nameController,
          'Customer Name',
          Icons.person,
        ),
        buildTextField(
          phoneController,
          'Phone Number',
          Icons.phone,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 10),
        buildClothingSelector(),
        const SizedBox(height: 25),
        const Text(
          'Measurements (in inches)',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        buildTextField(
          chestController,
          'Chest',
          Icons.straighten,
          keyboardType: TextInputType.number,
        ),
        buildTextField(
          waistController,
          'Waist',
          Icons.straighten,
          keyboardType: TextInputType.number,
        ),
        buildTextField(
          lengthController,
          'Length',
          Icons.height,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: addOrder,
            icon: const Icon(Icons.add),
            label: const Text(
              'Add Tailoring Order',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8E5AA7),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        buildStatusSection(),
      ],
    );
  }

  Widget buildStatusSection() {
    final tabs = [
      'Order History',
      'Received',
      'Stitching',
      'Ready',
      'Delivered',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Order Management',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF51305F),
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 45,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: tabs.length,
            itemBuilder: (context, index) {
              final selected = selectedTab == index;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedTab = index;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF8E5AA7)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: const Color(0xFF8E5AA7),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      tabs[index],
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : const Color(0xFF6A4775),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        if (filteredOrders.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Text(
                  '🧵',
                  style: TextStyle(fontSize: 45),
                ),
                SizedBox(height: 10),
                Text(
                  'No orders here yet',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        else
          ...filteredOrders.map(
            (order) => buildOrderCard(order),
          ),
      ],
    );
  }

  Widget buildOrderCard(TailoringOrder order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: const Color(0xFFE8D5F2),
                child: Icon(
                  clothingIcon(order.clothing),
                  color: const Color(0xFF70437F),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      order.phone,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    IconButton(
  icon: const Icon(
    Icons.delete,
    color: Colors.red,
  ),
  onPressed: () {
    deleteOrder(order);
  },
),
                  ],
                ),
              ),
              Text(
                order.status == 'Delivered'
                    ? '✅'
                    : order.status == 'Ready'
                        ? '👗'
                        : order.status == 'Stitching'
                            ? '🧵'
                            : '📦',
                style: const TextStyle(fontSize: 25),
              ),
            ],
          ),
          const Divider(height: 25),
          Text(
            'Clothing: ${order.clothing}',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Chest: ${order.chest.isEmpty ? '-' : order.chest}"',
                ),
              ),
              Expanded(
                child: Text(
                  'Waist: ${order.waist.isEmpty ? '-' : order.waist}"',
                ),
              ),
              Expanded(
                child: Text(
                  'Length: ${order.length.isEmpty ? '-' : order.length}"',
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E9F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Status: ${order.status}',
              style: const TextStyle(
                color: Color(0xFF70437F),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (order.status != 'Delivered')
            DropdownButtonFormField<String>(
              value: order.status,
              decoration: InputDecoration(
                labelText: 'Update Order Status',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Order Received',
                  child: Text('📦 Order Received'),
                ),
                DropdownMenuItem(
                  value: 'Stitching',
                  child: Text('🧵 Stitching'),
                ),
                DropdownMenuItem(
                  value: 'Ready',
                  child: Text('👗 Ready'),
                ),
                DropdownMenuItem(
                  value: 'Delivered',
                  child: Text('🚚 Delivered'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  updateStatus(order, value);
                }
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              buildHeader(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: buildNewOrder(),
              ),
              const SizedBox(height: 40),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                color: const Color(0xFFF3E9F7),
                child: const Column(
                  children: [
                    Text(
                      'TailorMate',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5D356B),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Smart tailoring made simple 🧵',
                      style: TextStyle(
                        color: Color(0xFF704D79),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}