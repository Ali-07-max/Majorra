import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:Majorra/admin/admin_login.dart';
import 'package:Majorra/views/home/category_products_screen.dart';
import 'package:provider/provider.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_theme.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _searchController = TextEditingController();
IconData _getCategoryIcon(String category) {
  switch (category) {
    case 'Edible Salt':
      return Icons.restaurant;
    case 'Decor Salt':
      return Icons.brush;
    case 'Home & Kitchen':
      return Icons.kitchen;
    case 'Arts & Gift':
      return Icons.card_giftcard;
    default:
      return Icons.category;
  }
}
  final List<String> _categories = [
    'Edible Salt',
    'Decor Salt',
    'Home & Kitchen',
    'Arts & Gift',
  ];
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
    //  Provider.of<ProductProvider>(context, listen: false).fetchProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleCategoryChange(String category) {
    setState(() {
      _selectedCategory = category;
    });
  Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => CategoryProductsScreen(category: category),
  ),
);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Image.asset('assets/images/home_logo.png', height: 30),
        centerTitle: true,
        actions: [
          Consumer<CartProvider>(
            builder: (_, cart, __) => Stack(
              alignment: Alignment.center,
              children: [
                
                IconButton(
                  icon: const Icon(Icons.shopping_cart, color: Colors.black),
                  onPressed: () => context.push('/cart'),
                ),
        ],
            ),
          ),
         
        ],
      ),
      drawer: _buildDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAnimatedHeader(context),

              SizedBox(height: 16),
              _buildServicesCarousel(),
              // Categories
 SizedBox(
  height: 400, // Adjusted height for grid display
  child: GridView.count(
    padding: const EdgeInsets.all(16),
    crossAxisCount: 2,
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: 1.2,
    physics: const NeverScrollableScrollPhysics(), // Disable grid scrolling
    children: _categories.map((category) {
      final isSelected = category == _selectedCategory;
      // Map categories to appropriate icons
      final icon = _getCategoryIcon(category);
      
      return InkWell(
        onTap: () => _handleCategoryChange(category),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: isSelected ? Colors.white : AppColors.primary,
              ),
              const SizedBox(height: 8),
              Text(
                category,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }).toList(),
  ),
),
              
              
              const SizedBox(height: 16),
_buildImageCardRow(name: "Edible Salt",title: "Himalayan Edible Salt Products",text: "At Majorra, we proudly offer Himalayan edible salt—a pure, mineral-rich seasoning straight from the heart of the mountains. Himalayan salt brings a clean, natural taste you can feel good about. Taste the difference—naturally, with Majorra.",
  imagePath: "assets/images/pink_salt2.jpg",
),
 SizedBox(height: 6),
        _buildImageCardRow(name: "Decors", title: "Decors Salt Products", text: "At Majorra, our Himalayan salt lamps, candle holders, and decorative bowls bring natural beauty and a calming glow to any space. Hand-carved from pure pink salt, these pieces enhance your home with wellness, warmth, and timeless style", imagePath: "assets/images/pink_salt3.jpg", imageLeft: true),  
        SizedBox(height: 6),

        _buildImageCardRow(name: "Animal Lick Salt", title: "Himalayan ​Animal Lick Salt", text: "At Majorra, our Himalayan animal lick salt is a natural, mineral-rich block that supports hydration, bone strength, and overall livestock health. Sourced from pure Himalayan rock, it’s long-lasting, weather-resistant, and free from additives—ideal for cattle, horses, goats, and more", imagePath: "assets/images/horse.jpg") ,
          SizedBox(height: 16),
 buildFooter(context),
         ],
          ),
        ),
      ),
    );
  }
Widget _buildImageCardRow({
  required String name,
  required String title,
  required String text,
  required String imagePath,
  double imageWidth = 120.0,
  bool imageLeft = false, // If true, image appears before text
}) {
  bool isExpanded = false;

  return StatefulBuilder(
    builder: (context, setState) {
      // Underline width based on name length
      final double underlineWidth =
          (name.length * 8.0).clamp(0.0, double.infinity);

      // Text column: name, divider, title, expandable text
      Widget _textColumn = Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.normal,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: underlineWidth,
              height: 2.0,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
              maxLines: isExpanded ? null : 3,
              overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
            if (!isExpanded)
              TextButton(
                onPressed: () => setState(() => isExpanded = true),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Show More',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
            if (isExpanded)
              TextButton(
                onPressed: () => setState(() => isExpanded = false),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: const Text(
                  'Show Less',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
          ],
        ),
      );

      // Image card: will stretch to match text column height
      Widget _imageCard = SizedBox(
        width: imageWidth,
        child: Card(
          elevation: 10.0,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: double.infinity,
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
            ),
          ),
        ),
      );

      // Arrange children based on imageLeft flag
      final children = imageLeft
          ? [_imageCard, const SizedBox(width: 12.0), _textColumn]
          : [_textColumn, const SizedBox(width: 12.0), _imageCard];

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      );
    },
  );
}

  Widget _buildDrawer() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: AppColors.primary),
                ),
                const SizedBox(height: 12),
                Text(
                  auth.user?.name ?? 'Guest User',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (auth.user != null)
                  Text(auth.user!.email, style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          ListTile(leading: const Icon(Icons.home), title: const Text('Home'), onTap: () => Navigator.pop(context)),
         
          ListTile(
            leading: const Icon(Icons.shopping_cart),
            title: const Text('My Cart'),
            onTap: () {
              Navigator.pop(context);
              context.push('/cart');
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Wishlist'),
            onTap: () {
              Navigator.pop(context);
              context.push('/wishlist');
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Order History'),
            onTap: () {
              Navigator.pop(context);
              context.push('/orders');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Help & Support'),
            onTap: () {
              Navigator.pop(context);
              context.push('/support');
            },
          ),
          if (auth.isAuthenticated)
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                await auth.logout();
                context.pushReplacement('/login');
              },
            ),
          if (!auth.isAuthenticated)
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Login / Register'),
              onTap: () {
                Navigator.pop(context);
                context.push('/login');
              },
            ),
        ],
      ),
    );
  }
 Widget _buildServicesCarousel() {
      final CarouselSliderController _carouselController = CarouselSliderController();
  int _currentCarouselIndex = 0;
    final List<String> carouselImages = [
      'assets/images/LinkedIn.png',
      'assets/images/Behance.jpg',
      'assets/images/industrial-park.png',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Text(
            "What we serve?",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Column(
          children: [
            CarouselSlider(
         
              options: CarouselOptions(
                height: 200,
                autoPlay: true,
                enlargeCenterPage: true,
                aspectRatio: 16/9,
                autoPlayCurve: Curves.fastOutSlowIn,
                enableInfiniteScroll: true,
                autoPlayAnimationDuration: Duration(milliseconds: 800),
                autoPlayInterval: Duration(seconds: 3),
                viewportFraction: 0.8,
                onPageChanged: (index, reason) {
                  setState(() => _currentCarouselIndex = index);
                },
              ),
              items: carouselImages.map((imagePath) {
                return Container(
                  margin: EdgeInsets.all(6.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.transparent,
                        blurRadius: 6.0,
                        spreadRadius: 1.0,
                        offset: Offset(0, 2),)
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.asset(
                      imagePath,
                   width: 150,
                      height: 20,
                    ),
                  ),
                );
              }).toList(),
            ),

          ],
        ),
      ],
    );
  }
Widget buildFooter(BuildContext context) {
  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 4,
          offset: Offset(0, 2),
        ),
      ],
    ),
    padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'MAJORRA',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 23,
            letterSpacing: 2.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),

        // Contact and Links Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Contact Information
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'Contact Us : ',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => launchUrl(Uri.parse('mailto:majorrapremium@gmail.com')),
                    child: Text(
                      'majorrapremium@gmail.com',
                      style: TextStyle(
                        color: const Color.fromARGB(255, 227, 146, 146),
                        
                      ),
                    ),
                  ),
                  
                ],
              ),
            ),

            
          ],
        ),

        const SizedBox(height: 24),
        Divider(color: AppColors.primary, thickness: 1),
        const SizedBox(height: 16),

        // Social Media and Website
     Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Contact Information
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'Website : ',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => launchUrl(Uri.parse('https://majorra.com')),
                    child: Text(
                      'CLick here to visit',
                      style: TextStyle(
                        color: const Color.fromARGB(255, 227, 146, 146),
                        
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>  AdminLoginScreen(),
                      ),
                    ),
                    child: const Text(
                      '/admin',
                      style: TextStyle(
                        color: Color.fromARGB(255, 227, 146, 146),
                      ),
                    ),
                  ),
                ],
              ),
            ),]),

        const SizedBox(height: 16),
        Text(
          '© ${DateTime.now().year} Majjora. All rights reserved.',
          style: TextStyle(
            color: Colors.black,
            fontSize: 12,
          ),
        ),
      ],
    ),
  );
}
 Future<void> _launchUrl(Uri url) async {
  if (await canLaunchUrl(url)) {
    await launchUrl(url);
  } else {
    throw 'Could not launch $url';
  }
}
  Widget _buildAnimatedHeader(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    const name = 'MAJJORA';

    return Container(
      height: screenHeight * 0.35,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/home_background.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.06,
              vertical: screenHeight * 0.04,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.pink.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.04),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: screenWidth * 0.8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Himalayan ',
                            style: TextStyle(
                              fontSize: screenWidth * 0.06,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          AnimatedTextKit(
                            repeatForever: true,
                            animatedTexts: [
                              TyperAnimatedText(
                                'Edible Salt Products',
                                textStyle: TextStyle(
                                  fontSize: screenWidth * 0.06,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                speed: const Duration(milliseconds: 100),
                              ),
                              TyperAnimatedText(
                                'Decor Salt Products',
                                textStyle: TextStyle(
                                  fontSize: screenWidth * 0.06,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                speed: const Duration(milliseconds: 100),
                              ),
                              TyperAnimatedText(
                                'Animal Lick Salt',
                                textStyle: TextStyle(
                                  fontSize: screenWidth * 0.06,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                speed: const Duration(milliseconds: 100),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: screenHeight * 0.02,
                      horizontal: screenWidth * 0.04,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: screenWidth * 0.8),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  'Discover premium edible salt, decorative salt products, '
                                  'and natural animal lick salt at ',
                              style: TextStyle(
                                fontSize: screenWidth * 0.035,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: name,
                              style: TextStyle(
                                fontSize: screenWidth * 0.035,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text:
                                  ' crafted for purity, taste, and wellness in every crystal.',
                              style: TextStyle(
                                fontSize: screenWidth * 0.035,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFF4ABAB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.08,
                        vertical: screenHeight * 0.015,
                      ),
                    ),
                    onPressed: () {},
                    child: Text(
                      'Click here',
                      style: TextStyle(
                        fontSize: screenWidth * 0.04,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
