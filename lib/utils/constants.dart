import '../models/product.dart';
import '../models/user.dart';

/// Відступи та розміри в одному місці, щоб не розкидати "магічні числа".
class AppSizes {
  static const double padding = 16;
  static const double radius = 16;
  static const double cardImageHeight = 140;
  static const double cardHeight = 310;
}

const mockUser = User(
  id: 'u1',
  name: 'Іван Митрофанюк',
  email: 'ivan.mitrofaniuk@example.com',
);

/// Мок-дані (API-контракт поки що імітується локальним списком).
const mockProducts = <Product>[
  Product(
    id: 'p1',
    name: 'Бездротові навушники',
    description: 'Bluetooth 5.3, шумозаглушення, до 30 годин роботи.',
    price: 2499,
    category: ProductCategory.electronics,
  ),
  Product(
    id: 'p2',
    name: 'Clean Code',
    description: 'Книга Роберта Мартіна про чистий та підтримуваний код.',
    price: 799,
    category: ProductCategory.books,
  ),
  Product(
    id: 'p3',
    name: 'Худі oversize',
    description: 'Щільний бавовняний трикотаж, капюшон, кишеня-кенгуру.',
    price: 1299,
    category: ProductCategory.clothes,
  ),
  Product(
    id: 'p4',
    name: 'Кава в зернах 1 кг',
    description: 'Арабіка, середнє обсмаження, ноти шоколаду й горіха.',
    price: 650,
    category: ProductCategory.food,
  ),
  Product(
    id: 'p5',
    name: 'Механічна клавіатура',
    description: 'Hot-swap перемикачі, підсвітка, USB-C.',
    price: 3199,
    category: ProductCategory.electronics,
  ),
  Product(
    id: 'p6',
    name: 'Dart & Flutter у дії',
    description: 'Практичний посібник зі створення мобільних застосунків.',
    price: 899,
    category: ProductCategory.books,
  ),
];
