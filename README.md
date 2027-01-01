# MemberSpace — ระบบสมาชิกด้วย Vue.js

โปรเจกต์ตัวอย่างระบบสมาชิกแบบเรียบง่าย พัฒนาด้วย **Vue 3 + Vite + Tailwind CSS v4 + Supabase** และพร้อม Deploy บน **Vercel**

## ฟีเจอร์
- สมัครสมาชิกด้วยอีเมลและรหัสผ่าน
- เข้าสู่ระบบ / ออกจากระบบ
- รองรับการยืนยันอีเมลตามการตั้งค่า Supabase
- หน้า Dashboard สำหรับสมาชิก
- แก้ไขชื่อ-นามสกุลและเบอร์โทรศัพท์
- จัดเก็บข้อมูลด้วย Supabase PostgreSQL
- ป้องกันข้อมูลด้วย Row Level Security (RLS)
- Responsive รองรับมือถือ แท็บเล็ต และคอมพิวเตอร์

## เทคโนโลยี
- Vue 3 (Composition API)
- Vite
- Tailwind CSS 4
- Supabase Auth + PostgreSQL
- Vercel

## 1. ติดตั้งและรันในเครื่อง

ต้องติดตั้ง Node.js รุ่น LTS ก่อน จากนั้น Clone โปรเจกต์และติดตั้งแพ็กเกจ

```bash
git clone https://github.com/teesoftwareai/vuejsbasic.git
cd vuejsbasic
npm install
```

สร้างไฟล์ `.env` ที่ root ของโปรเจกต์ โดยคัดลอกจาก `.env.example`

```env
VITE_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

โค้ดยังรองรับชื่อตัวแปรเดิม `VITE_SUPABASE_ANON_KEY` เพื่อไม่ให้การตั้งค่า Vercel ที่มีอยู่เดิมใช้งานไม่ได้ แต่แนะนำให้เปลี่ยนเป็น `VITE_SUPABASE_PUBLISHABLE_KEY` ในการตั้งค่าใหม่

เปิด Supabase Dashboard > Project Settings > API Keys เพื่อคัดลอก Project URL และ Publishable key (ห้ามนำ Secret key หรือ service_role key มาใส่ใน Frontend)

รันโปรเจกต์:

```bash
npm run dev
```

เปิด URL ที่ Vite แสดงใน Terminal โดยทั่วไปคือ http://localhost:5173

## 2. ตั้งค่าฐานข้อมูล Supabase

1. เปิดโปรเจกต์ที่ https://supabase.com/dashboard
2. เปิดเมนู **SQL Editor**
3. เปิดไฟล์ `supabase/schema.sql` ใน Repository แล้วคัดลอก SQL ทั้งหมดไป Run
4. เปิด **Authentication > URL Configuration** และกำหนด Site URL เป็น URL ที่ใช้งานจริง
5. เพิ่ม Redirect URL สำหรับ localhost และโดเมน Vercel ของคุณ เช่น `http://localhost:5173/**` และ `https://your-project.vercel.app/**`

SQL จะสร้างตาราง `public.profiles`, เปิดใช้ RLS และกำหนดให้สมาชิกอ่าน/แก้ไขได้เฉพาะข้อมูลของตนเอง พร้อมสร้างโปรไฟล์อัตโนมัติเมื่อสมัครสมาชิก

## 3. Deploy บน Vercel

1. Push โปรเจกต์ขึ้น GitHub
2. เข้า https://vercel.com/new แล้ว Import Repository `teesoftwareai/vuejsbasic`
3. Framework Preset เลือก **Vite**
4. Build Command: `npm run build`
5. Output Directory: `dist`
6. ไปที่ Project Settings > Environment Variables แล้วเพิ่มค่าต่อไปนี้ให้ครบทั้ง Production, Preview และ Development ตามสภาพแวดล้อมที่ใช้งาน:
   - `VITE_SUPABASE_URL` = Project URL จาก Supabase
   - `VITE_SUPABASE_PUBLISHABLE_KEY` = Publishable key จาก Supabase
7. หากมี `VITE_SUPABASE_ANON_KEY` เดิมอยู่ โค้ดยังรองรับชื่อนี้ได้ แต่แนะนำให้ย้ายไปใช้ `VITE_SUPABASE_PUBLISHABLE_KEY`
8. กด Redeploy Deployment ล่าสุด เพื่อให้ Build ใหม่อ่าน Environment Variables ที่บันทึกไว้

ไฟล์ `vercel.json` ตั้งค่า rewrite สำหรับ Vue Router / SPA fallback ไว้แล้ว

## โครงสร้างโปรเจกต์

```text
vuejsbasic/
├── public/
├── src/
│   ├── lib/
│   │   └── supabase.js
│   ├── App.vue
│   ├── main.js
│   └── style.css
├── supabase/
│   └── schema.sql
├── .env.example
├── index.html
├── package.json
├── vercel.json
└── vite.config.js
```

## หมายเหตุด้านความปลอดภัย
- ใช้เฉพาะ Supabase Publishable key หรือ legacy anon key ใน Frontend
- ห้ามใส่ Supabase Secret key หรือ service_role key ใน `.env` ฝั่ง Vite หรือใน GitHub
- RLS เป็นตัวควบคุมสิทธิ์ข้อมูลในฐานข้อมูล อย่าปิด RLS ใน Production
- หากเปิด Email Confirmation สมาชิกต้องกดยืนยันอีเมลก่อนเข้าสู่ระบบได้

---
พัฒนาเป็นโปรเจกต์ตัวอย่างเพื่อการเรียนรู้และต่อยอดระบบสมาชิก
