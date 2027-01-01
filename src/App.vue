<script setup>
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { supabase, isSupabaseConfigured } from './lib/supabase'
import { Users, ShieldCheck, Mail, LockKeyhole, UserRound, Phone, LogOut, LayoutDashboard, CheckCircle2, AlertCircle, LoaderCircle, Sparkles } from 'lucide-vue-next'

const mode = ref('login')
const loading = ref(false)
const checking = ref(true)
const saving = ref(false)
const notice = ref('')
const noticeType = ref('success')
const user = ref(null)
const profile = ref({ full_name: '', phone: '' })
const form = ref({ full_name: '', email: '', password: '', phone: '' })
let authSubscription

const displayName = computed(() => profile.value.full_name || user.value?.email?.split('@')[0] || 'สมาชิก')
const initials = computed(() => displayName.value.trim().slice(0, 1).toUpperCase() || 'M')

function notify(message, type = 'success') {
  notice.value = message
  noticeType.value = type
  window.setTimeout(() => { notice.value = '' }, 4500)
}

async function loadProfile() {
  if (!user.value || !supabase) return
  const { data, error } = await supabase.from('profiles').select('full_name, phone').eq('id', user.value.id).maybeSingle()
  if (error) {
    notify('อ่านข้อมูลสมาชิกไม่สำเร็จ: ' + error.message, 'error')
    return
  }
  if (data) profile.value = { full_name: data.full_name || '', phone: data.phone || '' }
  else profile.value = { full_name: user.value.user_metadata?.full_name || '', phone: '' }
}

async function refreshSession() {
  if (!supabase) { checking.value = false; return }
  const { data } = await supabase.auth.getSession()
  user.value = data.session?.user ?? null
  if (user.value) await loadProfile()
  checking.value = false
}

async function submitAuth() {
  if (!supabase) return
  loading.value = true
  notice.value = ''
  try {
    if (mode.value === 'register') {
      const { data, error } = await supabase.auth.signUp({
        email: form.value.email.trim(),
        password: form.value.password,
        options: { data: { full_name: form.value.full_name.trim() } },
      })
      if (error) throw error
      if (data.session) {
        user.value = data.user
        await loadProfile()
        notify('สมัครสมาชิกเรียบร้อยแล้ว')
      } else {
        notify('สมัครเรียบร้อย กรุณาตรวจสอบอีเมลเพื่อยืนยันบัญชี')
        mode.value = 'login'
      }
    } else {
      const { data, error } = await supabase.auth.signInWithPassword({
        email: form.value.email.trim(), password: form.value.password,
      })
      if (error) throw error
      user.value = data.user
      await loadProfile()
      notify('เข้าสู่ระบบสำเร็จ ยินดีต้อนรับ')
    }
  } catch (error) {
    notify(error.message || 'เกิดข้อผิดพลาด กรุณาลองใหม่', 'error')
  } finally { loading.value = false }
}

async function saveProfile() {
  if (!supabase || !user.value) return
  saving.value = true
  try {
    const payload = { id: user.value.id, full_name: profile.value.full_name.trim(), phone: profile.value.phone.trim(), updated_at: new Date().toISOString() }
    const { error } = await supabase.from('profiles').upsert(payload)
    if (error) throw error
    notify('บันทึกข้อมูลสมาชิกแล้ว')
  } catch (error) { notify(error.message || 'บันทึกไม่สำเร็จ', 'error') }
  finally { saving.value = false }
}

async function signOut() {
  if (!supabase) return
  const { error } = await supabase.auth.signOut()
  if (error) notify(error.message, 'error')
  else { user.value = null; profile.value = { full_name: '', phone: '' }; form.value.password = ''; notify('ออกจากระบบแล้ว') }
}

onMounted(async () => {
  await refreshSession()
  if (supabase) {
    const { data } = supabase.auth.onAuthStateChange((_event, session) => {
      user.value = session?.user ?? null
      if (!user.value) profile.value = { full_name: '', phone: '' }
      else loadProfile()
    })
    authSubscription = data.subscription
  }
})
onUnmounted(() => authSubscription?.unsubscribe())
</script>

<template>
  <main class="relative min-h-screen overflow-hidden px-4 py-8 sm:px-6">
    <div class="pointer-events-none absolute -left-32 -top-32 h-96 w-96 rounded-full bg-indigo-600/15 blur-3xl"></div>
    <div class="pointer-events-none absolute -bottom-40 -right-24 h-[30rem] w-[30rem] rounded-full bg-cyan-500/10 blur-3xl"></div>
    <div class="relative mx-auto max-w-6xl">
      <header class="mb-12 flex items-center justify-between">
        <a href="/" class="flex items-center gap-3 no-underline">
          <div class="grid h-11 w-11 place-items-center rounded-2xl bg-indigo-500 text-white shadow-lg shadow-indigo-500/25"><Users :size="23" /></div>
          <div><div class="text-lg font-semibold tracking-tight text-white">Member<span class="text-indigo-400">Space</span></div><div class="text-xs text-slate-500">ระบบจัดการสมาชิก</div></div>
        </a>
        <div class="hidden items-center gap-2 rounded-full border border-slate-700/70 bg-slate-900/60 px-4 py-2 text-xs text-slate-400 sm:flex"><ShieldCheck :size="15" class="text-emerald-400" /> ปลอดภัยด้วย Supabase Auth</div>
      </header>

      <section v-if="checking" class="glass mx-auto flex max-w-md flex-col items-center rounded-3xl p-12 text-center">
        <LoaderCircle class="mb-4 animate-spin text-indigo-400" :size="30" /><p class="text-sm text-slate-400">กำลังตรวจสอบสถานะสมาชิก...</p>
      </section>

      <section v-else-if="!isSupabaseConfigured" class="glass mx-auto max-w-2xl rounded-3xl p-8 sm:p-10">
        <div class="mb-5 grid h-12 w-12 place-items-center rounded-2xl bg-amber-400/10 text-amber-300"><AlertCircle /></div>
        <p class="mb-2 text-xs font-semibold uppercase tracking-[.2em] text-amber-300">Setup required</p>
        <h1 class="mb-3 text-2xl font-semibold text-white">เชื่อมต่อ Supabase ก่อนเริ่มใช้งาน</h1>
        <p class="mb-6 text-sm leading-7 text-slate-400">สร้างโปรเจกต์ Supabase แล้วเพิ่ม Environment Variables ในไฟล์ <code class="rounded bg-slate-800 px-2 py-1 text-indigo-300">.env</code> และใน Vercel</p>
        <div class="space-y-3 rounded-2xl border border-slate-700 bg-slate-950/60 p-4 font-mono text-xs text-slate-300">
          <p>VITE_SUPABASE_URL=https://your-project.supabase.co</p>
          <p>VITE_SUPABASE_PUBLISHABLE_KEY=your-publishable-key</p>
        </div>
        <p class="mt-5 text-xs leading-6 text-slate-500">จากนั้นรัน SQL ใน <code>supabase/schema.sql</code> ผ่าน Supabase SQL Editor แล้ว Deploy ใหม่</p>
      </section>

      <section v-else-if="user" class="grid gap-6 lg:grid-cols-[.85fr_1.15fr]">
        <div class="glass rounded-3xl p-7 sm:p-9">
          <div class="mb-8 flex items-start justify-between">
            <div><p class="mb-2 text-xs font-semibold uppercase tracking-[.2em] text-indigo-300">Member dashboard</p><h1 class="text-2xl font-semibold text-white">ยินดีต้อนรับ 👋</h1></div>
            <button @click="signOut" class="flex items-center gap-2 rounded-xl border border-slate-700 px-3 py-2 text-xs text-slate-400 transition hover:border-rose-400/50 hover:text-rose-300"><LogOut :size="15" /> ออกจากระบบ</button>
          </div>
          <div class="mb-6 flex items-center gap-4 rounded-2xl border border-indigo-400/15 bg-indigo-400/[.06] p-4">
            <div class="grid h-14 w-14 shrink-0 place-items-center rounded-2xl bg-gradient-to-br from-indigo-500 to-violet-500 text-xl font-semibold text-white">{{ initials }}</div>
            <div class="min-w-0"><h2 class="truncate font-medium text-white">{{ displayName }}</h2><p class="truncate text-xs text-slate-400">{{ user.email }}</p></div>
            <span class="ml-auto rounded-full bg-emerald-400/10 px-3 py-1 text-[11px] text-emerald-300">สมาชิก</span>
          </div>
          <div class="space-y-4">
            <div class="flex items-center gap-3 text-sm text-slate-400"><Mail :size="17" class="text-indigo-300" /><span class="truncate">{{ user.email }}</span></div>
            <div class="flex items-center gap-3 text-sm text-slate-400"><ShieldCheck :size="17" class="text-emerald-300" /> บัญชีได้รับการยืนยันผ่านระบบ Supabase</div>
          </div>
          <div class="mt-8 rounded-2xl border border-slate-700/70 p-4"><div class="mb-1 flex items-center gap-2 text-sm text-slate-300"><Sparkles :size="16" class="text-amber-300" /> พื้นที่สมาชิกของคุณ</div><p class="text-xs leading-6 text-slate-500">จัดการข้อมูลส่วนตัวและดูแลบัญชีสมาชิกได้จากหน้านี้</p></div>
        </div>

        <div class="glass rounded-3xl p-7 sm:p-9">
          <div class="mb-7 flex items-center gap-3"><div class="grid h-10 w-10 place-items-center rounded-xl bg-slate-800 text-indigo-300"><LayoutDashboard :size="19" /></div><div><h2 class="font-semibold text-white">ข้อมูลส่วนตัว</h2><p class="text-xs text-slate-500">แก้ไขข้อมูลสมาชิกของคุณ</p></div></div>
          <form @submit.prevent="saveProfile" class="space-y-5">
            <label class="block"><span class="mb-2 block text-sm text-slate-300">ชื่อ - นามสกุล</span><div class="relative"><UserRound class="absolute left-3 top-3.5 text-slate-500" :size="17" /><input v-model="profile.full_name" class="field pl-10" placeholder="กรอกชื่อ - นามสกุล" maxlength="100" /></div></label>
            <label class="block"><span class="mb-2 block text-sm text-slate-300">อีเมล</span><div class="relative"><Mail class="absolute left-3 top-3.5 text-slate-500" :size="17" /><input :value="user.email" class="field cursor-not-allowed pl-10 opacity-60" disabled /></div></label>
            <label class="block"><span class="mb-2 block text-sm text-slate-300">เบอร์โทรศัพท์</span><div class="relative"><Phone class="absolute left-3 top-3.5 text-slate-500" :size="17" /><input v-model="profile.phone" class="field pl-10" placeholder="08X-XXX-XXXX" maxlength="20" /></div></label>
            <button :disabled="saving" class="flex w-full items-center justify-center gap-2 rounded-xl bg-indigo-500 px-5 py-3 font-medium text-white shadow-lg shadow-indigo-500/20 transition hover:bg-indigo-400 disabled:cursor-not-allowed disabled:opacity-60"><LoaderCircle v-if="saving" class="animate-spin" :size="17" /><CheckCircle2 v-else :size="17" /> {{ saving ? 'กำลังบันทึก...' : 'บันทึกข้อมูล' }}</button>
          </form>
        </div>
      </section>

      <section v-else class="grid items-center gap-12 lg:grid-cols-[1.05fr_.95fr]">
        <div class="max-w-xl">
          <div class="mb-6 inline-flex items-center gap-2 rounded-full border border-indigo-400/20 bg-indigo-400/10 px-4 py-2 text-xs text-indigo-200"><Sparkles :size="14" /> Simple • Secure • Modern</div>
          <h1 class="mb-6 text-4xl font-semibold leading-tight tracking-tight text-white sm:text-5xl">จัดการสมาชิก<br /><span class="bg-gradient-to-r from-indigo-300 via-violet-300 to-cyan-300 bg-clip-text text-transparent">ง่ายในที่เดียว</span></h1>
          <p class="mb-9 max-w-md text-sm leading-7 text-slate-400">ระบบสมาชิกตัวอย่างที่ใช้งานง่าย สมัครสมาชิก เข้าสู่ระบบ และจัดการข้อมูลส่วนตัวได้อย่างปลอดภัย</p>
          <div class="grid max-w-md grid-cols-2 gap-3">
            <div class="glass rounded-2xl p-4"><ShieldCheck class="mb-3 text-emerald-300" :size="21" /><p class="text-sm font-medium text-slate-200">ระบบยืนยันตัวตน</p><p class="mt-1 text-xs text-slate-500">Supabase Auth</p></div>
            <div class="glass rounded-2xl p-4"><Users class="mb-3 text-indigo-300" :size="21" /><p class="text-sm font-medium text-slate-200">ข้อมูลสมาชิก</p><p class="mt-1 text-xs text-slate-500">PostgreSQL + RLS</p></div>
          </div>
        </div>

        <div class="glass mx-auto w-full max-w-md rounded-3xl p-7 shadow-2xl shadow-black/20 sm:p-8">
          <div class="mb-7"><h2 class="text-2xl font-semibold text-white">{{ mode === 'login' ? 'เข้าสู่ระบบ' : 'สร้างบัญชีสมาชิก' }}</h2><p class="mt-2 text-xs text-slate-400">{{ mode === 'login' ? 'กรอกข้อมูลเพื่อเข้าสู่พื้นที่สมาชิก' : 'กรอกข้อมูลด้านล่างเพื่อสมัครสมาชิกใหม่' }}</p></div>
          <div class="mb-6 grid grid-cols-2 rounded-xl bg-slate-950/70 p-1">
            <button @click="mode = 'login'; notice = ''" :class="mode === 'login' ? 'bg-indigo-500 text-white shadow' : 'text-slate-400 hover:text-white'" class="rounded-lg py-2.5 text-sm transition">เข้าสู่ระบบ</button>
            <button @click="mode = 'register'; notice = ''" :class="mode === 'register' ? 'bg-indigo-500 text-white shadow' : 'text-slate-400 hover:text-white'" class="rounded-lg py-2.5 text-sm transition">สมัครสมาชิก</button>
          </div>
          <form @submit.prevent="submitAuth" class="space-y-4">
            <label v-if="mode === 'register'" class="block"><span class="mb-2 block text-xs text-slate-300">ชื่อ - นามสกุล</span><div class="relative"><UserRound class="absolute left-3 top-3.5 text-slate-500" :size="17" /><input v-model="form.full_name" required class="field pl-10" placeholder="ชื่อของคุณ" maxlength="100" /></div></label>
            <label class="block"><span class="mb-2 block text-xs text-slate-300">อีเมล</span><div class="relative"><Mail class="absolute left-3 top-3.5 text-slate-500" :size="17" /><input v-model="form.email" type="email" required autocomplete="email" class="field pl-10" placeholder="you@example.com" /></div></label>
            <label class="block"><span class="mb-2 block text-xs text-slate-300">รหัสผ่าน</span><div class="relative"><LockKeyhole class="absolute left-3 top-3.5 text-slate-500" :size="17" /><input v-model="form.password" type="password" required :minlength="6" :autocomplete="mode === 'login' ? 'current-password' : 'new-password'" class="field pl-10" placeholder="อย่างน้อย 6 ตัวอักษร" /></div></label>
            <button :disabled="loading" class="mt-2 flex w-full items-center justify-center gap-2 rounded-xl bg-indigo-500 px-5 py-3 text-sm font-medium text-white shadow-lg shadow-indigo-500/20 transition hover:bg-indigo-400 disabled:cursor-not-allowed disabled:opacity-60"><LoaderCircle v-if="loading" class="animate-spin" :size="17" />{{ loading ? 'กำลังดำเนินการ...' : mode === 'login' ? 'เข้าสู่ระบบ' : 'สมัครสมาชิก' }}</button>
          </form>
          <p class="mt-6 text-center text-xs leading-6 text-slate-500">การใช้งานเป็นไปตามนโยบายความปลอดภัยของระบบสมาชิก</p>
        </div>
      </section>

      <footer class="mt-14 flex flex-col items-center justify-between gap-3 border-t border-slate-800/80 pt-6 text-xs text-slate-600 sm:flex-row"><span>© 2027 MemberSpace. Built with Vue.js & Tailwind CSS.</span><span>Authentication powered by Supabase</span></footer>
    </div>
    <Transition enter-active-class="transition duration-200" enter-from-class="opacity-0 translate-y-2" enter-to-class="opacity-100 translate-y-0" leave-active-class="transition duration-150" leave-to-class="opacity-0">
      <div v-if="notice" class="fixed bottom-5 right-5 z-50 flex max-w-sm items-center gap-3 rounded-xl border px-4 py-3 text-sm shadow-2xl" :class="noticeType === 'error' ? 'border-rose-400/30 bg-rose-950 text-rose-100' : 'border-emerald-400/30 bg-emerald-950 text-emerald-100'"><AlertCircle v-if="noticeType === 'error'" :size="18" /><CheckCircle2 v-else :size="18" /><span>{{ notice }}</span></div>
    </Transition>
  </main>
</template>
