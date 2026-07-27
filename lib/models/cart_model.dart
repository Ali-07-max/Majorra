class CartItem {
  final String id;
  final String productId;
  final String name;
  final double price;
  final String imageBase64;
  int quantity;

  CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageBase64,
    this.quantity = 1,
  });

  double get totalPrice => price * quantity;

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'name': name,
    'price': price,
    'imageBase64': imageBase64,
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    id: json['id'],
    productId: json['productId'],
    name: json['name'],
    price: json['price'].toDouble(),
    imageBase64: json['imageBase64'],
    quantity: json['quantity'],
  );
}