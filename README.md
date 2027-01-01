# WebCraft CMS

ระบบสร้างเว็บไซต์สำเร็จรูปแนว WordPress + Wix พัฒนาด้วย Vue 3, Vite, Tailwind CSS และ Supabase พร้อม Google Drive media storage ผ่าน Google Apps Script

## Features
- Supabase authentication
- CMS dashboard, page manager, draft/publish status
- Visual section editor พร้อม preview
- Template library: Business, Shop, Portfolio, Blog, Landing Page, Restaurant
- Image upload ไปยัง Google Drive ผ่าน Apps Script API
- Site settings และ RLS policies
- Responsive admin workspace

## Setup
1. ติดตั้ง dependencies: `npm install`
2. ตั้งค่า `.env` ตาม `.env.example`
3. รัน SQL ทั้งหมดใน `supabase/schema.sql` ผ่าน Supabase SQL Editor
4. สมัครบัญชีผู้ใช้หนึ่งบัญชี แล้ว promote เป็น admin หากต้องการ:
   ```sql
   update public.profiles set role='admin'
   where id=(select id from auth.users where email='YOUR_EMAIL');
   ```
5. ตั้งค่า Google Apps Script ตามหัวข้อด้านล่าง
6. Deploy Vercel โดยตั้ง Environment Variables ให้ครบ แล้ว Redeploy

## Google Drive + Apps Script
ใช้โฟลเดอร์ Drive ID: `1w0qIhN_TRPHRPMetsIXSmYBPnWA5Ib-P`

1. เปิดโปรเจกต์ Apps Script ที่เป็นเจ้าของ Web App URL ที่ให้มา
2. แทนที่โค้ดด้วย `google-apps-script/Code.gs`
3. ไปที่ Project Settings > Script Properties เพิ่ม:
   - `DRIVE_FOLDER_ID` = `1w0qIhN_TRPHRPMetsIXSmYBPnWA5Ib-P`
   - `SUPABASE_URL` = Supabase Project URL
   - `SUPABASE_PUBLISHABLE_KEY` = Supabase Publishable key
4. กด Deploy > Manage deployments > Edit > New version แล้ว Deploy โดย Execute as: Me และตั้ง Who has access ตามนโยบายการใช้งาน (API ตรวจ access token กับ Supabase ก่อนอัปโหลด)
5. ใช้ URL /exec เดิมใน `VITE_GOOGLE_APPS_SCRIPT_URL`

ไฟล์รูปภาพจะถูกแชร์แบบ Anyone with the link / Viewer เพื่อให้แสดงบนหน้าเว็บที่เผยแพร่ได้ โปรดอย่าเก็บเอกสารส่วนตัวหรือไฟล์ที่ไม่ต้องการเผยแพร่ในโฟลเดอร์นี้

## Environment Variables
```env
VITE_SUPABASE_URL=https://YOUR_PROJECT.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
VITE_GOOGLE_APPS_SCRIPT_URL=https://script.google.com/macros/s/YOUR_DEPLOYMENT_ID/exec
```

## Important
- Never put Supabase secret/service_role keys in Vite or GitHub.
- SQL owner policies restrict page/media/settings rows to the authenticated owner.
- Current editor is a starter visual builder: blocks, template selection, image upload, page metadata, and draft/publish state. Public routing, ecommerce checkout, plugin ecosystem, reusable theme marketplace, and full drag-and-drop positioning are subsequent milestones.
