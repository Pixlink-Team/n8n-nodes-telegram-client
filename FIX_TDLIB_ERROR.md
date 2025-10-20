# رفع مشکل Dynamic Loading Error در n8n-nodes-telepilot

## 🔴 مشکل

هنگام استفاده از community node `@telepilotco/n8n-nodes-telepilot` در n8n، ممکن است با خطای زیر مواجه شوید:

```
Dynamic Loading Error: dlopen(/Users/mohsen/.n8n/nodes/node_modules/@telepilotco/tdlib-binaries-prebuilt/prebuilds/libtdjson.dylib, 0x0005): tried: '/Users/mohsen/.n8n/nodes/node_modules/@telepilotco/tdlib-binaries-prebuilt/prebuilds/libtdjson.dylib' (no such file)...
```

## 🔍 علت مشکل

این خطا به دلیل سه مشکل رخ می‌دهد:

1. **فایل Binary دانلود نشده**: کتابخانه native `libtdjson.dylib` (TDLib برای Telegram) باید از سرور دانلود شود اما postinstall script آن اجرا نشده است.

2. **مسیر اشتباه**: npm این dependency را به صورت nested نصب کرده است:
   - مسیر واقعی: `~/.n8n/nodes/node_modules/@telepilotco/n8n-nodes-telepilot/node_modules/@telepilotco/tdlib-binaries-prebuilt/`
   - مسیر مورد انتظار: `~/.n8n/nodes/node_modules/@telepilotco/tdlib-binaries-prebuilt/`

3. **Hard-coded Path**: کد از مسیر مطلق استفاده می‌کند که با nested dependencies سازگار نیست.

## ✅ راه‌حل

### روش خودکار (توصیه می‌شود)

پس از نصب `@telepilotco/n8n-nodes-telepilot` از داخل n8n، این اسکریپت را اجرا کنید:

```bash
./fix-tdlib.sh
```

این اسکریپت به طور خودکار:
- ✅ Dependencies را نصب می‌کند
- ✅ فایل `libtdjson.dylib` را دانلود می‌کند (حدود 18MB)
- ✅ Symlink لازم را ایجاد می‌کند

### روش دستی

اگر ترجیح می‌دهید به صورت دستی این کار را انجام دهید:

#### مرحله 1: نصب dependencies
```bash
cd ~/.n8n/nodes/node_modules/@telepilotco/n8n-nodes-telepilot
npm install
```

#### مرحله 2: دانلود فایل binary
```bash
cd ~/.n8n/nodes/node_modules/@telepilotco/n8n-nodes-telepilot/node_modules/@telepilotco/tdlib-binaries-prebuilt
npx node-pre-gyp install --library=static_library
```

#### مرحله 3: ایجاد symlink
```bash
mkdir -p ~/.n8n/nodes/node_modules/@telepilotco/tdlib-binaries-prebuilt
ln -sf ~/.n8n/nodes/node_modules/@telepilotco/n8n-nodes-telepilot/node_modules/@telepilotco/tdlib-binaries-prebuilt/prebuilds ~/.n8n/nodes/node_modules/@telepilotco/tdlib-binaries-prebuilt/prebuilds
```

## 📝 بررسی رفع مشکل

برای اطمینان از رفع مشکل:

```bash
ls -la ~/.n8n/nodes/node_modules/@telepilotco/tdlib-binaries-prebuilt/prebuilds/libtdjson.dylib
```

اگر فایل را دیدید، مشکل برطرف شده است ✅

## 🚀 اجرای n8n

حالا می‌توانید n8n را اجرا کنید:

```bash
n8n
```

و از node های Telegram استفاده کنید بدون هیچ خطایی!

## ⚠️ نکات مهم

- اگر `@telepilotco/n8n-nodes-telepilot` را حذف و دوباره نصب کنید، باید این اسکریپت را دوباره اجرا کنید.
- این مشکل مخصوص macOS است. در سیستم‌عامل‌های دیگر فایل binary متفاوت است (`.so` برای Linux و `.dll` برای Windows).

## 🐛 گزارش مشکل

اگر پس از اجرای این اسکریپت همچنان با مشکل مواجه شدید، لطفاً یک issue در GitHub ایجاد کنید.

## 📚 منابع

- [TDLib Documentation](https://core.telegram.org/tdlib)
- [n8n Community Nodes](https://docs.n8n.io/integrations/community-nodes/)
- [Telepilot Package](https://www.npmjs.com/package/@telepilotco/n8n-nodes-telepilot)
