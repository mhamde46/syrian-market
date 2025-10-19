# السوق السورية الإلكترونية - Syrian Electronic Market

تطبيق متكامل للتجارة الإلكترونية مصمم خصيصاً للسوق السوري، يوفر منصة شاملة للبيع والشراء مع نظام مزادات متقدم ونظام تقييم وقسائم خصم ومستويات مستخدمين.

## 🌟 الميزات الرئيسية

### 🔐 نظام المصادقة والحسابات
- تسجيل دخول وإنشاء حساب آمن
- إدارة الملف الشخصي
- نظام التحقق من الهوية
- إعادة تعيين كلمة المرور

### 🛍️ نظام البيع والشراء
- إضافة وإدارة المنتجات
- تصنيفات متنوعة للمنتجات
- نظام البحث والفلترة المتقدم
- عرض المنتجات المباعة مؤخراً
- سلة التسوق وإدارة الطلبات

### 🏆 نظام المزادات
- إنشاء مزادات للمنتجات
- المشاركة في المزايدة
- تتبع المزادات النشطة والمنتهية
- إشعارات المزايدة في الوقت الفعلي

### ⭐ نظام التقييم والمراجعات
- تقييم البائعين والمشترين بنظام 5 نجوم
- كتابة مراجعات مفصلة
- عرض تقييمات المنتجات
- حساب متوسط التقييمات

### 🎫 نظام القسائم والخصومات
- إنشاء وإدارة قسائم الخصم
- أنواع مختلفة من القسائم (نسبي، ثابت، شحن مجاني)
- تطبيق القسائم على الطلبات
- تتبع استخدام القسائم

### 💎 نظام الاشتراكات
- **خطة مجانية**: 5 منتجات، 2 مزاد، 3 صور لكل منتج
- **خطة أساسية** (15,000 ل.س/شهر): 25 منتج، 10 مزادات، 8 صور، تحليلات أساسية
- **خطة مميزة** (35,000 ل.س/شهر): 100 منتج، 50 مزاد، 15 صورة، تحليلات متقدمة، دعم مميز

### 🏅 نظام رفع المستوى
- **7 مستويات**: مبتدئ، برونزي، فضي، ذهبي، بلاتيني، ماسي، خبير
- نقاط خبرة للأنشطة المختلفة
- مكافآت ومزايا لكل مستوى
- نظام الإنجازات والشارات

### 📱 واجهة المستخدم
- تصميم عصري ومتجاوب
- دعم اللغة العربية بالكامل
- تجربة مستخدم سهلة ومريحة
- تحسين للهواتف الذكية والأجهزة اللوحية

## 🛠️ التقنيات المستخدمة

### Frontend
- **Flutter**: إطار العمل الرئيسي للتطبيق
- **Dart**: لغة البرمجة
- **Provider**: إدارة الحالة
- **Material Design**: نظام التصميم

### Backend & Database
- **Firebase Firestore**: قاعدة البيانات السحابية
- **Firebase Auth**: نظام المصادقة
- **Firebase Storage**: تخزين الملفات والصور

### الحزم والمكتبات
```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^2.24.2
  firebase_auth: ^4.15.3
  cloud_firestore: ^4.13.6
  firebase_storage: ^11.5.6
  provider: ^6.1.1
  image_picker: ^1.0.4
  cached_network_image: ^3.3.0
  intl: ^0.18.1
```

## 📁 هيكل المشروع

```
lib/
├── main.dart                 # نقطة دخول التطبيق
├── models/                   # نماذج البيانات
│   ├── user_model.dart
│   ├── product_model.dart
│   ├── auction_model.dart
│   ├── rating_model.dart
│   ├── coupon_model.dart
│   ├── order_model.dart
│   ├── subscription_model.dart
│   └── level_model.dart
├── services/                 # خدمات التطبيق
│   ├── auth_service.dart
│   ├── product_service.dart
│   ├── auction_service.dart
│   ├── rating_service.dart
│   ├── coupon_service.dart
│   ├── order_service.dart
│   ├── subscription_service.dart
│   └── level_service.dart
├── providers/                # مزودات الحالة
│   ├── auth_provider.dart
│   ├── product_provider.dart
│   ├── auction_provider.dart
│   ├── rating_provider.dart
│   └── coupon_provider.dart
├── screens/                  # شاشات التطبيق
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── profile_screen.dart
│   ├── products_screen.dart
│   ├── product_details_screen.dart
│   ├── add_product_screen.dart
│   ├── auctions_screen.dart
│   ├── cart_screen.dart
│   └── settings_screen.dart
└── utils/                    # أدوات مساعدة
    └── auth_wrapper.dart
```

## 🚀 التثبيت والتشغيل

### المتطلبات
- Flutter SDK (3.0.0 أو أحدث)
- Dart SDK (2.17.0 أو أحدث)
- Android Studio أو VS Code
- حساب Firebase

### خطوات التثبيت

1. **استنساخ المشروع**
```bash
git clone <repository-url>
cd souq_syria_app
```

2. **تثبيت التبعيات**
```bash
flutter pub get
```

3. **إعداد Firebase**
   - إنشاء مشروع جديد في Firebase Console
   - إضافة تطبيق Android/iOS
   - تحميل ملف `google-services.json` (Android) أو `GoogleService-Info.plist` (iOS)
   - وضع الملف في المجلد المناسب

4. **تشغيل التطبيق**
```bash
flutter run
```

### إعداد قاعدة البيانات

قم بإنشاء المجموعات التالية في Firestore:
- `users` - بيانات المستخدمين
- `products` - المنتجات
- `auctions` - المزادات
- `ratings` - التقييمات
- `coupons` - القسائم
- `orders` - الطلبات
- `subscriptions` - الاشتراكات
- `user_levels` - مستويات المستخدمين

## 📊 نماذج البيانات

### نموذج المستخدم (UserModel)
```dart
class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String profileImage;
  final UserType userType;
  final DateTime createdAt;
  // ... المزيد من الخصائص
}
```

### نموذج المنتج (ProductModel)
```dart
class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final List<String> images;
  final String sellerId;
  final ProductCondition condition;
  final ProductStatus status;
  // ... المزيد من الخصائص
}
```

### نموذج المزاد (AuctionModel)
```dart
class AuctionModel {
  final String id;
  final String productId;
  final double startingPrice;
  final double currentPrice;
  final DateTime startTime;
  final DateTime endTime;
  final List<BidModel> bids;
  final AuctionStatus status;
  // ... المزيد من الخصائص
}
```

## 🔧 الاستخدام

### إضافة منتج جديد
```dart
final product = ProductModel(
  name: 'اسم المنتج',
  description: 'وصف المنتج',
  price: 100000,
  category: 'إلكترونيات',
  // ... باقي البيانات
);

await productProvider.addProduct(product);
```

### إنشاء مزاد
```dart
final auction = AuctionModel(
  productId: 'product_id',
  startingPrice: 50000,
  startTime: DateTime.now(),
  endTime: DateTime.now().add(Duration(days: 7)),
  // ... باقي البيانات
);

await auctionProvider.createAuction(auction);
```

### إضافة تقييم
```dart
await ratingProvider.addRating(
  fromUserId: 'user_id',
  toUserId: 'seller_id',
  rating: 5.0,
  review: 'خدمة ممتازة',
  type: RatingType.seller,
);
```

## 🎯 نظام النقاط والمستويات

### كسب نقاط الخبرة
- **بيع منتج**: 50 نقطة + مكافأة حسب القيمة
- **شراء منتج**: 20 نقطة + مكافأة حسب القيمة
- **ربح مزاد**: 75 نقطة
- **تقييم إيجابي**: 25 نقطة
- **أول عملية بيع**: 200 نقطة

### المستويات والمكافآت
- **كل 5 مستويات**: قسيمة خصم
- **كل 10 مستويات**: ميزة مميزة
- **مستويات خاصة**: شارات وألقاب

## 🛡️ الأمان والخصوصية

- تشفير جميع البيانات الحساسة
- مصادقة آمنة عبر Firebase Auth
- قواعد أمان Firestore محكمة
- حماية من الوصول غير المصرح به
- نسخ احتياطية منتظمة للبيانات

## 🧪 الاختبار

تشغيل الاختبارات:
```bash
flutter test
```

الاختبارات المتوفرة:
- اختبارات الوحدة للنماذج
- اختبارات التكامل للخدمات
- اختبارات واجهة المستخدم

## 📈 الأداء والتحسين

- تحميل البيانات بشكل تدريجي (Pagination)
- تخزين مؤقت للصور والبيانات
- ضغط الصور قبل الرفع
- تحسين استعلامات قاعدة البيانات
- إدارة ذكية للذاكرة

## 🔄 التحديثات المستقبلية

- [ ] نظام الدفع الإلكتروني
- [ ] تطبيق ويب مصاحب
- [ ] نظام الإشعارات المتقدم
- [ ] تحليلات مفصلة للمبيعات
- [ ] نظام الشحن والتوصيل
- [ ] دعم العملات المتعددة

## 🤝 المساهمة

نرحب بالمساهمات! يرجى اتباع الخطوات التالية:

1. Fork المشروع
2. إنشاء فرع للميزة الجديدة
3. Commit التغييرات
4. Push للفرع
5. إنشاء Pull Request

## 📄 الترخيص

هذا المشروع مرخص تحت رخصة MIT - راجع ملف [LICENSE](LICENSE) للتفاصيل.

## 📞 التواصل والدعم

- **البريد الإلكتروني**: support@souq-syria.com
- **الموقع الإلكتروني**: https://souq-syria.com
- **التليجرام**: @SouqSyriaSupport

## 🙏 شكر وتقدير

شكر خاص لجميع المساهمين والمطورين الذين ساعدوا في إنجاز هذا المشروع.

---

**تم تطوير هذا التطبيق بـ ❤️ للسوق السوري**

