import 'package:flutter/material.dart';
import 'package:simple_food_ui/Advanture%20app/advanture_splash.dart'
    as adventure;
import 'package:simple_food_ui/Bank%20App/bankhome_screen.dart' as bank;
import 'package:simple_food_ui/Beauty%20Products/product_screen.dart' as beauty;
import 'package:simple_food_ui/CorporateWellness/HomeScreen.dart' as wellness;
import 'package:simple_food_ui/Drone%20App/drone_dashboard.dart' as drone;
import 'package:simple_food_ui/Management/management_dashboard.dart'
    as management;
import 'package:simple_food_ui/MindScap/dashboard.dart' as mindscape;
import 'package:simple_food_ui/On%20Boarding%20Screen/onboarding_screen.dart'
    as onboarding;
import 'package:simple_food_ui/SignIn%20Pages/dashboard_screen.dart' as signin;
import 'package:simple_food_ui/Todo%20App%20UI/project_dashboard.dart' as todo;
import 'package:simple_food_ui/Weater%20App/UI/weather_ui.dart' as weather;
import 'package:simple_food_ui/car%20app/car_dashboard.dart' as car;
import 'package:simple_food_ui/doctor_appointment_UI/doctor_dashboard.dart'
    as doctor;
import 'package:simple_food_ui/easypaisa/home_screen.dart' as easypaisa;
import 'package:simple_food_ui/fitness%20app/fitness_homescreen.dart'
    as fitness;
import 'package:simple_food_ui/money%20management/dashboard_screen.dart'
    as money;
import 'package:simple_food_ui/project_management/project_dashboard.dart'
    as project;
import 'package:simple_food_ui/sadapay/home_screen.dart' as sadapay;
import 'package:simple_food_ui/shoes_App/shoes_dashboard.dart' as shoes;

void main() {
  runApp(Dashboard());
}

class Dashboard extends StatelessWidget {
  Dashboard({super.key});

  final List<_UiItem> _items = [
    _UiItem(
      title: 'Doctor Appointment',
      subtitle: 'Medical booking',
      icon: Icons.medical_services_outlined,
      color: const Color(0xff5C6BC0),
      builder: () => const doctor.DoctorDashboard(),
    ),
    _UiItem(
      title: 'Bank App',
      subtitle: 'Accounts and transfers',
      icon: Icons.account_balance_outlined,
      color: const Color(0xff1F8A70),
      builder: () => bank.BankHomeScreen(),
    ),
    _UiItem(
      title: 'Beauty Products',
      subtitle: 'Skincare catalog',
      icon: Icons.spa_outlined,
      color: const Color(0xffC96F8B),
      builder: () => const beauty.SkinProductScreen(),
    ),
    _UiItem(
      title: 'Drone App',
      subtitle: 'Flight dashboard',
      icon: Icons.flight_outlined,
      color: const Color(0xffE68A5C),
      builder: () => const drone.DroneDashboard(),
    ),
    _UiItem(
      title: 'Adventure',
      subtitle: 'Travel exploration',
      icon: Icons.landscape_outlined,
      color: const Color(0xff367C77),
      builder: () => const adventure.AdvantureSplash(),
    ),
    _UiItem(
      title: 'Car App',
      subtitle: 'Vehicle showcase',
      icon: Icons.directions_car_outlined,
      color: const Color(0xff3D5A80),
      builder: () => const car.CarDashboard(),
    ),
    _UiItem(
      title: 'Fitness',
      subtitle: 'Workout tracking',
      icon: Icons.fitness_center,
      color: const Color(0xffE63946),
      builder: () => const fitness.FitnessHomeScreen(),
    ),
    _UiItem(
      title: 'Mindscape',
      subtitle: 'Wellness experience',
      icon: Icons.self_improvement_outlined,
      color: const Color(0xff6D597A),
      builder: () => const mindscape.MindScapeDashboard(),
    ),
    _UiItem(
      title: 'Money Management',
      subtitle: 'Budget and expenses',
      icon: Icons.wallet_outlined,
      color: const Color(0xff3A86FF),
      builder: () => const money.MoneyDashboard(),
    ),
    _UiItem(
      title: 'Onboarding',
      subtitle: 'First-run experience',
      icon: Icons.auto_awesome_outlined,
      color: const Color(0xff9D4EDD),
      builder: () => onboarding.OnboardingScreen(
        'images/onboarding/1.png',
        'Welcome',
        'Discover a thoughtful onboarding experience.',
      ),
    ),
    _UiItem(
      title: 'Sign In',
      subtitle: 'Authentication screens',
      icon: Icons.login_outlined,
      color: const Color(0xff4361EE),
      builder: () => const signin.SigninDashboard(),
    ),
    _UiItem(
      title: 'Shoes App',
      subtitle: 'Sneaker shopping',
      icon: Icons.shopping_bag_outlined,
      color: const Color(0xffD62828),
      builder: () => shoes.ShoesDashboard(),
    ),
    _UiItem(
      title: 'Management',
      subtitle: 'Team and meetings',
      icon: Icons.groups_outlined,
      color: const Color(0xff0A3E7B),
      builder: () => const management.ManagementDashboard(),
    ),
    _UiItem(
      title: 'Project Management',
      subtitle: 'Tasks and planning',
      icon: Icons.view_kanban_outlined,
      color: const Color(0xffF4A261),
      builder: () => const project.ProjectDashboard(),
    ),
    _UiItem(
      title: 'Todo App',
      subtitle: 'Daily project checklist',
      icon: Icons.checklist_rounded,
      color: const Color(0xff2A9D8F),
      builder: () => const todo.ProjectDashBoard(),
    ),
    _UiItem(
      title: 'Weather',
      subtitle: 'Forecast experience',
      icon: Icons.cloud_outlined,
      color: const Color(0xff315C9F),
      builder: () => weather.WeatherUI(),
    ),
    _UiItem(
      title: 'Easypaisa',
      subtitle: 'Digital wallet',
      icon: Icons.payments_outlined,
      color: const Color(0xff078A3A),
      builder: () => const easypaisa.HomeScreen(),
    ),
    _UiItem(
      title: 'SadaPay',
      subtitle: 'Payments dashboard',
      icon: Icons.credit_card_outlined,
      color: const Color(0xff2C2C54),
      builder: () => const sadapay.SadaPayScreen(),
    ),
    _UiItem(
      title: 'Corporate Wellness',
      subtitle: 'Health and meetings',
      icon: Icons.favorite_outline,
      color: const Color(0xff7A8BFF),
      builder: () => const wellness.HomeScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter UI Gallery',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff6750A4),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xffF6F7FB),
      ),
      home: _UiGallery(items: _items),
    );
  }
}

class _UiItem {
  const _UiItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.builder,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget Function() builder;
}

class _UiGallery extends StatelessWidget {
  const _UiGallery({required this.items});

  final List<_UiItem> items;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1200
        ? 4
        : width >= 800
        ? 3
        : width >= 520
        ? 2
        : 1;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(
            pinned: true,
            expandedHeight: 184,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: EdgeInsets.fromLTRB(20, 0, 20, 18),
              title: Text(
                'Flutter UI Gallery',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              background: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xff6750A4), Color(0xff8F7BE8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = items[index];
                return _UiCard(
                  item: item,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => item.builder()),
                    );
                  },
                );
              }, childCount: items.length),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                mainAxisExtent: 150,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UiCard extends StatelessWidget {
  const _UiCard({required this.item, required this.onTap});

  final _UiItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(item.icon, color: item.color, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: const Color(0xff6B7280)),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: item.color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  List<Widget> createRecommend() {
    List<Widget> pills = [];

    List<String> food = [
      'Popular',
      'Breakfast',
      'Salad',
      'Burger',
      'Roast',
      'Fries',
      'Fish',
    ];
    List<String> foodIconLink = [
      'https://cdn-icons-png.flaticon.com/512/599/599502.png',
      'https://cdn-icons-png.flaticon.com/512/7093/7093198.png',
      'https://cdn-icons-png.flaticon.com/512/3075/3075977.png',
      'https://cdn-icons-png.flaticon.com/512/135/135715.png',
      'https://cdn-icons-png.flaticon.com/512/1046/1046751.png',
      'https://cdn-icons-png.flaticon.com/512/590/590717.png',
      'https://cdn-icons-png.flaticon.com/512/8737/8737671.png',
    ];
    int i = 0;
    while (i < food.length) {
      Padding pill = Padding(
        padding: const EdgeInsets.all(5),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white54),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 20,
                  child: Image(image: NetworkImage(foodIconLink[i])),
                ),
                Text(food[i], style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      );
      pills.add(pill);
      i++;
    }
    return pills;
  }

  List<Widget> createFoodCard(BuildContext context) {
    List<Widget> foodCards = [];
    List<String> foodImages = [
      './images/foodimages/1.jpg',
      './images/foodimages/2.jpg',
      './images/foodimages/3.jpg',
      './images/foodimages/4.jpg',
      './images/foodimages/5.jpg',
    ];

    int i = 0;

    while (i < 5) {
      Padding foodcard = Padding(
        padding: const EdgeInsets.all(10),
        child: Material(
          color: const Color(0xff12151e),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => openFood(foodImages[i - 1]),
                ),
              );
            },
            child: Ink(
              decoration: BoxDecoration(
                color: const Color(0xff171f2c),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircleAvatar(
                        radius: 45,
                        backgroundImage: AssetImage(foodImages[i]),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Text(
                              "60kcl",
                              style: TextStyle(
                                color: Color(0xffd1f64f),
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(width: 20),
                            Text(
                              "789",
                              style: TextStyle(
                                color: Color(0xffd1f64f),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 5, bottom: 5),
                          child: Text(
                            "Slicing with Fruit",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          "This is good food to eat\n Food with lots of benifits\n Try this out now",
                          style: TextStyle(
                            fontSize: 12,
                            color: Color.fromARGB(255, 199, 199, 199),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      foodCards.add(foodcard);
      i++;
    }
    return foodCards;
  }

  Widget openFood(String imagelink) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff12151e),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const ImageIcon(
              NetworkImage(
                "https://cdn-icons-png.flaticon.com/512/2961/2961957.png",
              ),
            ),
          ),
        ],
        title: const Center(child: Text("Fresh Rice")),
      ),
      backgroundColor: const Color(0xff12151e),
      body: Column(
        children: [
          CircleAvatar(radius: 150, backgroundImage: AssetImage(imagelink)),
          // Container(
          //   color: Colors.red,
          //   child: Image.asset(),
          // ),
          Container(
            margin: const EdgeInsets.only(
              top: 5,
              left: 10,
              right: 10,
              bottom: 10,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color.fromARGB(255, 187, 187, 187),
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        "799",
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      Text(
                        "Kcal",
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text("799", style: TextStyle(color: Colors.white)),
                      Text("Kcal", style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text("799", style: TextStyle(color: Colors.white)),
                      Text("Kcal", style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text("799", style: TextStyle(color: Colors.white)),
                      Text("Kcal", style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text("799", style: TextStyle(color: Colors.white)),
                      Text("Kcal", style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 52, 59, 80),
                borderRadius: BorderRadius.vertical(
                  top: Radius.elliptical(50, 50),
                ),
              ),
              child: ListView(children: recommendList()),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> recommendList() {
    List<Widget> foodList = [];
    List<String> foodImages = [
      './images/foodimages/1.jpg',
      './images/foodimages/2.jpg',
      './images/foodimages/3.jpg',
      './images/foodimages/4.jpg',
      './images/foodimages/5.jpg',
    ];

    int i = 0;

    while (i < 5) {
      Padding foodcard = Padding(
        padding: const EdgeInsets.only(
          left: 15.0,
          right: 15,
          top: 2,
          bottom: 2,
        ),
        child: Container(
          margin: const EdgeInsets.only(top: 20),
          decoration: BoxDecoration(
            color: const Color(0xff171f2c),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    radius: 45,
                    backgroundImage: AssetImage(foodImages[i]),
                  ),
                ),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          "60kcl",
                          style: TextStyle(
                            color: Color(0xffd1f64f),
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(width: 20),
                        Text(
                          "789",
                          style: TextStyle(
                            color: Color(0xffd1f64f),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 5, bottom: 5),
                      child: Text(
                        "Slicing with Fruit",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      "This is good food to eat\n Food with lots of benifits\n Try this out now",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color.fromARGB(255, 199, 199, 199),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      foodList.add(foodcard);
      i++;
    }
    return foodList;
  }

  Widget HeroEffect(String tag, String path, double width) {
    return Hero(
      tag: tag,
      child: SizedBox(
        width: width,
        child: Image(image: AssetImage(path)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff12151e),
      body: Column(
        children: [
          const SizedBox(height: 70),
          const Padding(
            padding: EdgeInsets.only(left: 8.0, right: 8.0, bottom: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Hello,\nKristen",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage(
                    "https://images.pexels.com/photos/15545223/pexels-photo-15545223.jpeg",
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: createRecommend(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 15, left: 8.0, right: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Popular 3253", style: TextStyle(color: Colors.white)),
                ImageIcon(
                  NetworkImage(
                    "https://cdn-icons-png.flaticon.com/512/9702/9702724.png",
                  ),
                  color: Colors.white,
                ),
              ],
            ),
          ),
          Expanded(child: ListView(children: createFoodCard(context))),
        ],
      ),
    );
  }
}
