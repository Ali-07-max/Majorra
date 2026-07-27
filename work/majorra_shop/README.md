# Majorra Shop

## Overview
Majorra Shop is a Flutter application designed for managing and purchasing products online. It features an admin interface for product management, a product catalog, and a shopping cart for users.

## Features
- Admin screen for adding, editing, and deleting products.
- Product details screen to view individual product information.
- Shopping cart functionality to manage selected items.
- Responsive design for a seamless user experience.

## Project Structure
```
majorra_shop
├── lib
│   ├── main.dart                  # Entry point of the application
│   ├── models
│   │   └── product_model.dart      # Product model class
│   ├── services
│   │   └── product_service.dart     # Service for fetching products
│   ├── providers
│   │   ├── product_provider.dart     # Provider for product state management
│   │   └── cart_provider.dart        # Provider for cart state management
│   ├── screens
│   │   ├── admin_screen.dart        # Admin interface for product management
│   │   ├── product_details_screen.dart # Screen for product details
│   │   └── cart_screen.dart         # Screen for viewing the shopping cart
│   ├── widgets
│   │   ├── product_card.dart        # Widget for displaying product summary
│   │   └── cart_item.dart           # Widget for displaying cart items
│   └── utils
│       └── constants.dart           # Constants used throughout the app
├── pubspec.yaml                    # Flutter configuration file
└── README.md                       # Project documentation
```

## Setup Instructions
1. Clone the repository:
   ```
   git clone <repository-url>
   ```
2. Navigate to the project directory:
   ```
   cd majorra_shop
   ```
3. Install dependencies:
   ```
   flutter pub get
   ```
4. Run the application:
   ```
   flutter run
   ```

## Usage
- **Admin Screen**: Access the admin screen to manage products.
- **Product Details**: Click on a product to view its details and add it to the cart.
- **Cart**: View and manage items in the shopping cart.

## Contributing
Contributions are welcome! Please open an issue or submit a pull request for any enhancements or bug fixes.

## License
This project is licensed under the MIT License. See the LICENSE file for details.