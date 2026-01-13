class Matcha {
  final int? id;
  final String name;
  final String desc;
  final int price;

  Matcha(this.name, this.desc, this.price, {this.id});

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'desc': desc,
    'price': price,
  };

  factory Matcha.fromJson(Map<String, dynamic> json) => Matcha(
    json['name'] as String? ?? 'Unknown',
    json['desc'] as String? ?? 'No description',
    json['price'] as int? ?? 0,
    id: json['id'] as int?,
  );
}

class CartItem {
  final Matcha matcha;
  int quantity;

  CartItem({required this.matcha, this.quantity = 1});

  int get totalPrice => matcha.price * quantity;
}