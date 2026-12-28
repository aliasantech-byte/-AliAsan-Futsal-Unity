class_name BoardData
extends RefCounted

const JOBS := {
	"employee": {"title": "کارمند اداری", "salary": 25000000, "expenses": 18000000, "description": "حقوق ثابت و هزینه‌های متعادل"},
	"technician": {"title": "تکنسین فنی", "salary": 32000000, "expenses": 23000000, "description": "درآمد بیشتر همراه با هزینه زندگی بالاتر"},
	"freelancer": {"title": "فریلنسر", "salary": 22000000, "expenses": 14000000, "description": "درآمد متغیر و هزینه پایه کمتر"}
}

const ASSETS := {
	"gold": {"title": "بسته طلای آموزشی", "category": "طلا", "price": 12000000, "income": 0, "volatility": 0.08},
	"currency": {"title": "سبد ارز آموزشی", "category": "ارز", "price": 10000000, "income": 0, "volatility": 0.10},
	"shop": {"title": "کسب‌وکار کوچک", "category": "کسب‌وکار", "price": 30000000, "income": 4500000, "volatility": 0.05},
	"property": {"title": "ملک اجاره‌ای", "category": "املاک", "price": 85000000, "income": 9000000, "volatility": 0.04},
	"fund": {"title": "سهام شرکت فرضی", "category": "سهام", "price": 18000000, "income": 1200000, "volatility": 0.12},
	"fast_business": {"title": "طرح توسعه شرکت", "category": "کسب‌وکار بزرگ", "price": 150000000, "income": 22000000, "volatility": 0.07},
	"commercial": {"title": "واحد تجاری", "category": "املاک تجاری", "price": 220000000, "income": 28000000, "volatility": 0.06}
}

const BOARD := [
	{"type":"salary","title":"دریافت حقوق","description":"حقوق ماهانه و درآمدهای دارایی‌ها محاسبه می‌شوند."},
	{"type":"opportunity","title":"فرصت خرید","description":"فرصت خرید یک دارایی آموزشی."},
	{"type":"expense","title":"هزینه زندگی","description":"یک هزینه پیش‌بینی‌نشده پرداخت می‌کنی."},
	{"type":"market","title":"خبر بازار","description":"قیمت دارایی‌ها ممکن است تغییر کند."},
	{"type":"event","title":"اتفاق زندگی","description":"یک اتفاق تصادفی رخ می‌دهد."},
	{"type":"charity","title":"کمک اجتماعی","description":"می‌توانی کمک خیریه اختیاری انجام دهی."},
	{"type":"opportunity","title":"فرصت خرید","description":"فرصت خرید یک دارایی آموزشی."},
	{"type":"salary","title":"روز حقوق","description":"درآمد ماهانه محاسبه می‌شود."},
	{"type":"expense","title":"هزینه تعمیر","description":"هزینه‌ای برای تعمیر یا نگهداری."},
	{"type":"event","title":"اتفاق زندگی","description":"یک اتفاق تصادفی رخ می‌دهد."},
	{"type":"market","title":"خبر بازار","description":"قیمت دارایی‌ها ممکن است تغییر کند."},
	{"type":"opportunity","title":"فرصت خرید","description":"فرصت خرید یک دارایی آموزشی."},
	{"type":"salary","title":"روز حقوق","description":"درآمد ماهانه محاسبه می‌شود."},
	{"type":"expense","title":"هزینه درمان و خدمات","description":"هزینه‌ای غیرمنتظره در بازی."},
	{"type":"event","title":"پروژه جانبی","description":"شانس دریافت درآمد اضافه."},
	{"type":"charity","title":"کمک اجتماعی","description":"می‌توانی کمک خیریه اختیاری انجام دهی."},
	{"type":"opportunity","title":"فرصت خرید","description":"فرصت خرید یک دارایی آموزشی."},
	{"type":"market","title":"خبر بازار","description":"قیمت دارایی‌ها ممکن است تغییر کند."},
	{"type":"salary","title":"روز حقوق","description":"درآمد ماهانه محاسبه می‌شود."},
	{"type":"event","title":"اتفاق زندگی","description":"یک اتفاق تصادفی رخ می‌دهد."},
	{"type":"expense","title":"هزینه پیش‌بینی‌نشده","description":"هزینه‌ای از موجودی کم می‌شود."},
	{"type":"opportunity","title":"فرصت خرید","description":"فرصت خرید یک دارایی آموزشی."},
	{"type":"salary","title":"روز حقوق","description":"درآمد ماهانه محاسبه می‌شود."},
	{"type":"event","title":"انتخاب مهم","description":"یک رخداد تازه در مسیر مالی."}
]
