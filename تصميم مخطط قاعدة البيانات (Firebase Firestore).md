# تصميم مخطط قاعدة البيانات (Firebase Firestore)

## 1. Users (المستخدمون)
- `uid`: string (معرف المستخدم الفريد من Firebase Authentication)
- `email`: string
- `username`: string
- `phone_number`: string
- `city`: string
- `account_level`: string (مثال: 'عادي', 'مميز', 'ذهبي')
- `seller_rating`: number (متوسط تقييم البائع)
- `buyer_rating`: number (متوسط تقييم المشتري)
- `successful_sales_count`: number (عدد المبيعات الناجحة بتقييم 5 نجوم)
- `created_at`: timestamp

## 2. Products (المنتجات)
- `product_id`: string (معرف المنتج الفريد)
- `seller_id`: string (معرف البائع)
- `name`: string
- `description`: string
- `images`: array of strings (روابط صور المنتج)
- `price`: number
- `category`: string
- `condition`: string (مثال: 'جديد', 'مستعمل')
- `status`: string (مثال: 'معروض للبيع', 'مباع', 'محذوف')
- `is_auction`: boolean
- `created_at`: timestamp
- `updated_at`: timestamp

## 3. Auctions (المزادات)
- `auction_id`: string (معرف المزاد الفريد)
- `product_id`: string (معرف المنتج المرتبط بالمزاد)
- `seller_id`: string
- `start_price`: number
- `current_bid`: number
- `highest_bidder_id`: string (معرف المزايد الأعلى)
- `start_time`: timestamp
- `end_time`: timestamp
- `status`: string (مثال: 'نشط', 'انتهى', 'ملغى')
- `winner_id`: string (معرف الفائز بالمزاد)
- `final_price`: number

## 4. Orders (الطلبات/المبيعات)
- `order_id`: string (معرف الطلب الفريد)
- `buyer_id`: string
- `seller_id`: string
- `product_id`: string
- `price`: number (السعر النهائي)
- `order_type`: string (مثال: 'شراء مباشر', 'مزاد')
- `status`: string (مثال: 'قيد التنفيذ', 'مكتمل', 'ملغى')
- `created_at`: timestamp
- `completed_at`: timestamp

## 5. Reviews (التقييمات)
- `review_id`: string (معرف التقييم الفريد)
- `order_id`: string (معرف الطلب المرتبط بالتقييم)
- `reviewer_id`: string (معرف المستخدم الذي قام بالتقييم)
- `reviewed_user_id`: string (معرف المستخدم الذي تم تقييمه)
- `rating`: number (من 1 إلى 5)
- `comment`: string
- `role`: string (مثال: 'بائع', 'مشتري')
- `created_at`: timestamp

## 6. Coupons (القسائم)
- `coupon_id`: string (معرف القسيمة الفريد)
- `seller_id`: string (معرف البائع الذي أنشأ القسيمة)
- `code`: string (رمز القسيمة)
- `discount_type`: string (مثال: 'نسبة مئوية', 'مبلغ ثابت')
- `discount_value`: number
- `min_purchase_amount`: number (الحد الأدنى للشراء لتطبيق القسيمة)
- `usage_limit`: number (عدد مرات الاستخدام الكلي)
- `used_count`: number (عدد مرات الاستخدام الحالية)
- `expiry_date`: timestamp
- `is_active`: boolean
- `created_at`: timestamp

## 7. Subscriptions (الاشتراكات)
- `subscription_id`: string (معرف الاشتراك الفريد)
- `user_id`: string
- `plan_name`: string (مثال: 'أساسي', 'مميز', 'ذهبي')
- `start_date`: timestamp
- `end_date`: timestamp
- `is_active`: boolean
- `auto_renew`: boolean
- `created_at`: timestamp

## 8. AccountLevels (مستويات الحساب - كولكشن منفصلة لتحديد الميزات لكل مستوى)
- `level_name`: string (مثال: 'عادي', 'مميز', 'ذهبي')
- `description`: string
- `features`: array of strings (قائمة بالميزات المتاحة لهذا المستوى)
- `commission_rate`: number (نسبة العمولة لهذا المستوى)
- `product_limit`: number (عدد المنتجات المسموح بها)


