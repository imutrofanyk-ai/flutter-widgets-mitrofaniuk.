# Архітектура mobile_widgets_app

Документ описує чотири аспекти застосунку: шари та залежності, потік стану, дерево віджетів і контракт API (mock).
Діаграми написано в Mermaid, GitHub відображає їх автоматично.

## 1. Архітектура шарів

```mermaid
flowchart TB
    subgraph UI["Presentation (lib/screens)"]
        HS[HomeScreen]
        PS[ProductsScreen]
        PRS[ProfileScreen]
        SS[ShowcaseScreen]
    end
    subgraph W["Reusable widgets (lib/widgets)"]
        CB[CustomButton]
        PW[ProfileWidget]
        AC[AnimatedCounter]
        PC[ProductCard]
    end
    subgraph ST["State (lib/utils/app_state.dart)"]
        AS[AppState<br/>ChangeNotifier]
        SC[AppScope<br/>InheritedNotifier]
    end
    subgraph M["Models and data (lib/models, lib/utils)"]
        U[User]
        P[Product]
        K[constants.dart<br/>mockUser, mockProducts]
        T[themes.dart]
    end
    HS --> W
    PS --> W
    PRS --> W
    SS --> W
    UI -- "AppScope.of(context)" --> SC
    SC --> AS
    AS --> U
    AS --> P
    K --> U
    K --> P
    W --> U
    W --> P
```

Правила залежностей: екрани знають про віджети та стан; віджети не знають про `AppState`, вони отримують дані й колбеки через параметри;
`AppState` залежить лише від моделей.

## 2. Потік стану (state flow)

```mermaid
sequenceDiagram
    actor User as Користувач
    participant PC as ProductCard
    participant PS as ProductsScreen
    participant AS as AppState
    participant SC as AppScope
    participant HS as HomeScreen (Badge, статистика)
    participant PRS as ProfileScreen
    User->>PC: свайп / натискання серця
    PC->>PS: onFavoriteToggle()
    PS->>AS: toggleFavorite(product)
    AS->>AS: змінює _favoriteProducts
    AS-->>SC: notifyListeners()
    SC-->>HS: перебудова (лічильник «Обране»)
    SC-->>PRS: перебудова (список обраних)
    User->>PC: кнопка «У кошик»
    PC->>PS: onAddToCart()
    PS->>AS: addToCart(product)
    AS->>AS: _cartItemsCount += 1
    AS-->>SC: notifyListeners()
    SC-->>HS: оновлює Badge у AppBar
```

## 3. Дерево віджетів

```mermaid
flowchart TD
    A[MyApp] --> B[AppScope]
    B --> C[MaterialApp<br/>AppThemes.light / dark]
    C --> D[HomeScreen]
    D --> E[Scaffold]
    E --> F[AppBar<br/>Badge cart_count]
    E --> G[Body: вибрана вкладка]
    E --> H[NavigationBar<br/>4 вкладки]
    G --> T1[Головна: DashboardTab]
    G --> T2[ProductsScreen]
    G --> T3[ProfileScreen]
    G --> T4[ShowcaseScreen]
    T1 --> PW1[ProfileWidget compact]
    T1 --> AC1[AnimatedCounter]
    T1 --> ST[StatTile × 2]
    T1 --> CB1[CustomButton danger<br/>Очистити кошик]
    T2 --> GV[GridView.builder]
    GV --> PC[ProductCard × 6<br/>Dismissible, shimmer, zoom]
    T3 --> PW2[ProfileWidget]
    T3 --> FL[Список обраних товарів]
    T4 --> CB2[CustomButton: усі варіанти]
    T4 --> PW3[ProfileWidget<br/>isCompact switch]
    T4 --> AC2[AnimatedCounter]
```

## 4. Контракт API (mock)

У застосунку немає реального сервера: дані беруться з `lib/utils/constants.dart` (`mockUser`, `mockProducts`).
Нижче контракт, який ці дані імітують. Якщо додати бекенд, моделі `User` і `Product` не зміняться.

| Метод | Ендпоінт | Опис | Відповідь |
|---|---|---|---|
| GET | `/api/user/me` | Поточний користувач | `User` |
| PATCH | `/api/user/me` | Змінити імʼя | `User` |
| GET | `/api/products` | Список товарів | `Product[]` |
| POST | `/api/favorites/{productId}` | Додати в обране | `204 No Content` |
| DELETE | `/api/favorites/{productId}` | Прибрати з обраного | `204 No Content` |
| POST | `/api/cart/items` | Додати товар у кошик | `{ "count": number }` |
| DELETE | `/api/cart` | Очистити кошик | `204 No Content` |

Приклад моделей:

```json
// User
{ "id": "u1", "name": "Іван Митрофанюк", "email": "ivan.mitrofaniuk@example.com" }

// Product
{ "id": "p1", "name": "Бездротові навушники", "description": "Bluetooth 5.3", "price": 2499.0, "category": "electronics", "imageUrl": null }
```

Відповідність дій у застосунку та API:

```mermaid
flowchart LR
    A1[toggleFavorite] -.-> E1["POST / DELETE /api/favorites/{id}"]
    A2[addToCart] -.-> E2["POST /api/cart/items"]
    A3[clearCart] -.-> E3["DELETE /api/cart"]
    A4["edit name (ProfileScreen)"] -.-> E4["PATCH /api/user/me"]
    A5[mockProducts] -.-> E5["GET /api/products"]
```
