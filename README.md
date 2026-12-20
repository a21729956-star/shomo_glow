# Shomo Glow 🕯

متجر شموع مصنوعة يدوياً — Flutter + Firebase.

## التشغيل
```
flutter pub get
flutter run
```

## تنظيم الكود (lib/)
| الفولدر | شن فيه |
|---|---|
| `main.dart` | نقطة البداية والـ routes |
| `style.dart` | الألوان والخطوط ومسارات الصور |
| `classes/` | البيانات والوراثة (المستخدمين، المنتجات، السلة، الطلبيات) |
| `firebase/` | الدخول وقاعدة البيانات Firestore |
| `pages/` | الصفحات الكاملة |
| `parts/` | القطع المشتركة بين الصفحات |

## الوراثة
| الأب | الأبناء |
|---|---|
| `AppUser` | Customer · Admin · Guest |
| `Product` | SaleProduct |
| `ProductBag` | Cart · Favorites |
| `BannerSlide` | ShopBanner · OfferBanner |
| `VideoFeature` | ComingSoonVideo · DeliveryVideo |
| `AuthFormState` | SignIn · Join |
