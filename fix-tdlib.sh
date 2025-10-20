#!/bin/bash

# اسکریپت برای رفع مشکل Dynamic Loading Error در n8n-nodes-telepilot
# این اسکریپت باید پس از نصب community node @telepilotco/n8n-nodes-telepilot اجرا شود

set -e

echo "🔍 در حال بررسی وجود n8n-nodes-telepilot..."

TELEPILOT_DIR="$HOME/.n8n/nodes/node_modules/@telepilotco/n8n-nodes-telepilot"
TDLIB_NESTED="$TELEPILOT_DIR/node_modules/@telepilotco/tdlib-binaries-prebuilt"
TDLIB_FLAT="$HOME/.n8n/nodes/node_modules/@telepilotco/tdlib-binaries-prebuilt"

if [ ! -d "$TELEPILOT_DIR" ]; then
    echo "❌ خطا: n8n-nodes-telepilot نصب نشده است."
    echo "لطفاً ابتدا از n8n، این community node را نصب کنید."
    exit 1
fi

echo "✅ n8n-nodes-telepilot پیدا شد"

# مرحله 1: نصب dependencies
echo ""
echo "📦 مرحله 1: نصب dependencies..."
cd "$TELEPILOT_DIR"
npm install

# مرحله 2: دانلود فایل binary
echo ""
echo "⬇️  مرحله 2: دانلود فایل libtdjson.dylib..."
cd "$TDLIB_NESTED"
npx node-pre-gyp install --library=static_library

# بررسی موفقیت دانلود
if [ ! -f "$TDLIB_NESTED/prebuilds/libtdjson.dylib" ]; then
    echo "❌ خطا: دانلود فایل libtdjson.dylib ناموفق بود"
    exit 1
fi

echo "✅ فایل libtdjson.dylib دانلود شد"

# مرحله 3: ایجاد symlink
echo ""
echo "🔗 مرحله 3: ایجاد symlink..."

# ایجاد دایرکتوری اگر وجود ندارد
mkdir -p "$TDLIB_FLAT"

# حذف symlink قدیمی اگر وجود دارد
if [ -L "$TDLIB_FLAT/prebuilds" ] || [ -d "$TDLIB_FLAT/prebuilds" ]; then
    rm -rf "$TDLIB_FLAT/prebuilds"
fi

# ایجاد symlink جدید
ln -sf "$TDLIB_NESTED/prebuilds" "$TDLIB_FLAT/prebuilds"

echo "✅ symlink ایجاد شد"

# بررسی نهایی
echo ""
echo "🔍 بررسی نهایی..."
if [ -f "$TDLIB_FLAT/prebuilds/libtdjson.dylib" ]; then
    echo ""
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║           ✅ رفع مشکل با موفقیت انجام شد!                ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo ""
    echo "حالا می‌توانید n8n را اجرا کنید و از node های Telegram استفاده کنید."
    echo "برای اجرای n8n: n8n"
else
    echo "❌ خطا: فایل در مسیر مورد انتظار قابل دسترسی نیست"
    exit 1
fi
