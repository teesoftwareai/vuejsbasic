<script setup>
import { computed, onMounted, ref } from 'vue'
import { supabase } from '../lib/supabase'
import {
  LayoutDashboard, FileText, Palette, Images, Settings, Plus, Eye, Save,
  Globe, Trash2, ChevronRight, Monitor, Smartphone, Upload, LoaderCircle,
  ExternalLink, GripVertical, Type, Image as ImageIcon, AlignLeft, LogOut
} from 'lucide-vue-next'

const props = defineProps({ user: { type: Object, required: true } })
const emit = defineEmits(['sign-out'])
const activeTab = ref('pages')
const pages = ref([])
const selectedPage = ref(null)
const loading = ref(false)
const uploading = ref(false)
const message = ref('')
const site = ref({ site_name: 'เว็บไซต์ของฉัน', logo_url: '', primary_color: '#635bff', description: '' })
const templates = [
  { id: 'studio', name: 'Creative Studio', category: 'Portfolio', color: '#7657f6', description: 'เว็บเอเจนซีและครีเอทีฟ', hero: 'สร้างสรรค์สิ่งที่แตกต่าง', sub: 'เปลี่ยนไอเดียให้กลายเป็นประสบการณ์ดิจิทัลที่น่าจดจำ' },
  { id: 'business', name: 'Business Pro', category: 'ธุรกิจ', color: '#0e7490', description: 'เว็บไซต์บริษัทและบริการ', hero: 'เติบโตไปด้วยกัน', sub: 'โซลูชันที่ช่วยให้ธุรกิจของคุณก้าวไปข้างหน้า' },
  { id: 'shop', name: 'Minimal Shop', category: 'ร้านค้า', color: '#b45309', description: 'หน้าร้านสินค้าออนไลน์', hero: 'สิ่งดี ๆ ที่คัดสรรเพื่อคุณ', sub: 'ค้นพบคอลเลกชันใหม่และสินค้าคุณภาพที่เราตั้งใจเลือก' },
  { id: 'blog', name: 'Editorial Blog', category: 'บล็อก', color: '#be185d', description: 'บทความและนิตยสาร', hero: 'เรื่องราวที่อยากแบ่งปัน', sub: 'แรงบันดาลใจ ความรู้ และเรื่องราวใหม่ ๆ ในทุกวัน' },
  { id: 'landing', name: 'Launch Page', category: 'Landing Page', color: '#16a34a', description: 'หน้าโปรโมตสินค้าและแคมเปญ', hero: 'เริ่มต้นสิ่งใหม่วันนี้', sub: 'ทุกความสำเร็จเริ่มต้นจากก้าวแรก' },
  { id: 'restaurant', name: 'Taste Restaurant', category: 'ร้านอาหาร', color: '#c2410c', description: 'เว็บไซต์ร้านอาหารและคาเฟ่', hero: 'รสชาติที่ทำให้ทุกวันพิเศษ', sub: 'วัตถุดิบคุณภาพและความใส่ใจในทุกจาน' },
]
const template = computed(() => templates.find(t => t.id === selectedPage.value?.template_key) || templates[0])
const previewBlocks = computed(() => selectedPage.value?.content?.blocks || [])
const driveFolder = '1w0qIhN_TRPHRPMetsIXSmYBPnWA5Ib-P'
const appsScriptUrl = import.meta.env.VITE_GOOGLE_APPS_SCRIPT_URL || 'https://script.google.com/macros/s/AKfycbweF7XAWKUC-W6f4_yp7n6HrUnM_7QxBwuwXYnXDDH0NXDOSoPyJrVRyYiMqxZX86CV/exec'

function tell(text) { message.value = text; window.setTimeout(() => message.value = '', 4500) }
function blankPage() {
  return { id: null, title: 'หน้าใหม่', slug: 'new-page', template_key: 'studio', status: 'draft', content: { blocks: [
    { type: 'hero', title: 'หัวข้อเว็บไซต์ของคุณ', text: 'เพิ่มคำอธิบายที่น่าสนใจให้กับเว็บไซต์', image: '', button: 'ดูเพิ่มเติม' },
    { type: 'text', title: 'เกี่ยวกับเรา', text: 'เขียนรายละเอียดเกี่ยวกับธุรกิจหรือเว็บไซต์ของคุณได้ที่นี่' }
  ] } }
}
async function loadPages() {
  if (!supabase) return
  loading.value = true
  const { data, error } = await supabase.from('cms_pages').select('*').order('updated_at', { ascending: false })
  if (error) tell('โหลดหน้าเว็บไม่สำเร็จ: ' + error.message)
  else {
    pages.value = data || []
    if (pages.value.length) openPage(pages.value[0])
  }
  const { data: settings } = await supabase.from('cms_site_settings').select('*').eq('user_id', props.user.id).maybeSingle()
  if (settings) site.value = { site_name: settings.site_name || 'เว็บไซต์ของฉัน', logo_url: settings.logo_url || '', primary_color: settings.primary_color || '#635bff', description: settings.description || '' }
  loading.value = false
}
function openPage(page) {
  selectedPage.value = JSON.parse(JSON.stringify(page))
  activeTab.value = 'editor'
}
function newPage() { selectedPage.value = blankPage(); activeTab.value = 'editor' }
function useTemplate(t) {
  if (!selectedPage.value) selectedPage.value = blankPage()
  selectedPage.value.template_key = t.id
  selectedPage.value.content.blocks[0].title = t.hero
  selectedPage.value.content.blocks[0].text = t.sub
  site.value.primary_color = t.color
  activeTab.value = 'editor'
}
async function savePage() {
  if (!supabase || !selectedPage.value) return
  loading.value = true
  const payload = { user_id: props.user.id, title: selectedPage.value.title, slug: selectedPage.value.slug.toLowerCase().replace(/[^a-z0-9ก-๙-]+/g, '-').replace(/^-|-$/g, ''), template_key: selectedPage.value.template_key, status: selectedPage.value.status, content: selectedPage.value.content, updated_at: new Date().toISOString() }
  const result = selectedPage.value.id
    ? await supabase.from('cms_pages').update(payload).eq('id', selectedPage.value.id).select().single()
    : await supabase.from('cms_pages').insert(payload).select().single()
  loading.value = false
  if (result.error) tell('บันทึกไม่สำเร็จ: ' + result.error.message)
  else { selectedPage.value = result.data; const i = pages.value.findIndex(p => p.id === result.data.id); if (i >= 0) pages.value[i] = result.data; else pages.value.unshift(result.data); tell('บันทึกหน้าเว็บเรียบร้อยแล้ว') }
}
async function deletePage(page) {
  if (!confirm('ต้องการลบหน้านี้ใช่หรือไม่?')) return
  const { error } = await supabase.from('cms_pages').delete().eq('id', page.id)
  if (error) tell('ลบไม่สำเร็จ: ' + error.message)
  else { pages.value = pages.value.filter(p => p.id !== page.id); if (selectedPage.value?.id === page.id) selectedPage.value = null; tell('ลบหน้าเว็บแล้ว') }
}
function addBlock(type) {
  if (!selectedPage.value) newPage()
  const defaults = {
    hero: { type, title: 'หัวข้อหลักของคุณ', text: 'คำอธิบายสั้น ๆ ที่บอกจุดเด่นของเว็บไซต์', image: '', button: 'เริ่มต้นใช้งาน' },
    text: { type, title: 'หัวข้อเนื้อหา', text: 'คลิกเพื่อแก้ไขข้อความส่วนนี้ เพิ่มเนื้อหาที่ต้องการนำเสนอให้ผู้เข้าชมเว็บไซต์' },
    image: { type, title: 'แกลเลอรีรูปภาพ', text: '', image: '' },
    cta: { type, title: 'พร้อมเริ่มต้นหรือยัง?', text: 'ติดต่อเราเพื่อรับข้อมูลเพิ่มเติม', button: 'ติดต่อเรา' }
  }
  selectedPage.value.content.blocks.push(defaults[type])
}
function moveBlock(index, delta) {
  const blocks = selectedPage.value.content.blocks, target = index + delta
  if (target < 0 || target >= blocks.length) return
  ;[blocks[index], blocks[target]] = [blocks[target], blocks[index]]
}
function removeBlock(index) { selectedPage.value.content.blocks.splice(index, 1) }
async function uploadImage(event, block = null) {
  const file = event.target.files?.[0]
  if (!file) return
  if (!file.type.startsWith('image/')) { tell('รองรับเฉพาะไฟล์รูปภาพ'); return }
  if (file.size > 5 * 1024 * 1024) { tell('ไฟล์ต้องมีขนาดไม่เกิน 5 MB'); return }
  uploading.value = true
  try {
    const accessToken = (await supabase.auth.getSession()).data.session?.access_token
    if (!accessToken) throw new Error('กรุณาเข้าสู่ระบบใหม่')
    const base64 = await new Promise((resolve, reject) => {
      const reader = new FileReader()
      reader.onload = () => resolve(String(reader.result).split(',')[1])
      reader.onerror = reject
      reader.readAsDataURL(file)
    })
    const response = await fetch(appsScriptUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'text/plain;charset=utf-8' },
      body: JSON.stringify({ action: 'upload', fileName: file.name, mimeType: file.type, base64, accessToken, folderId: driveFolder })
    })
    const result = await response.json()
    if (!result.success) throw new Error(result.error || 'อัปโหลดไม่สำเร็จ')
    const { error: mediaError } = await supabase.from('cms_media').insert({ user_id: props.user.id, file_name: file.name, mime_type: file.type, file_size: file.size, drive_file_id: result.id, public_url: result.url })
    if (mediaError) throw mediaError
    if (block) block.image = result.url
    else site.value.logo_url = result.url
    tell('อัปโหลดรูปภาพไปยัง Google Drive แล้ว')
  } catch (error) { tell('อัปโหลดไม่สำเร็จ: ' + error.message) }
  finally { uploading.value = false; event.target.value = '' }
}
async function saveSettings() {
  const { error } = await supabase.from('cms_site_settings').upsert({ user_id: props.user.id, ...site.value, updated_at: new Date().toISOString() }, { onConflict: 'user_id' })
  tell(error ? 'บันทึกตั้งค่าไม่สำเร็จ: ' + error.message : 'บันทึกการตั้งค่าเว็บไซต์แล้ว')
}
onMounted(loadPages)
</script>

<template>
  <div class="cms-shell">
    <header class="cms-topbar">
      <div class="flex items-center gap-3"><div class="cms-mark">W</div><div><strong class="text-white">WebCraft <span class="text-violet-300">CMS</span></strong><p class="text-[11px] text-slate-400">Website Builder</p></div><span class="cms-divider"></span><span class="hidden text-xs text-slate-400 sm:block">{{ site.site_name }}</span></div>
      <div class="flex items-center gap-2"><span class="hidden text-xs text-slate-400 md:block">{{ user.email }}</span><button class="cms-quiet" @click="emit('sign-out')"><LogOut :size="15"/> ออกจากระบบ</button></div>
    </header>
    <div class="cms-layout">
      <aside class="cms-sidebar">
        <p class="cms-side-label">WORKSPACE</p>
        <button v-for="item in [{id:'overview',label:'ภาพรวม',icon:LayoutDashboard},{id:'pages',label:'จัดการหน้าเว็บ',icon:FileText},{id:'templates',label:'เทมเพลต',icon:Palette},{id:'media',label:'คลังรูปภาพ',icon:Images},{id:'settings',label:'ตั้งค่าเว็บไซต์',icon:Settings}]" :key="item.id" @click="activeTab=item.id" :class="['cms-nav',activeTab===item.id?'active':'']"><component :is="item.icon" :size="17"/>{{ item.label }}<ChevronRight v-if="activeTab===item.id" class="ml-auto" :size="14"/></button>
        <div class="cms-side-bottom"><div class="rounded-xl border border-slate-700/70 bg-slate-900/60 p-3"><p class="text-xs font-medium text-white">พื้นที่จัดเก็บรูปภาพ</p><p class="mt-1 text-[11px] text-slate-500">Google Drive Connected</p><div class="mt-3 h-1.5 rounded-full bg-slate-800"><div class="h-full w-1/3 rounded-full bg-violet-400"></div></div></div></div>
      </aside>
      <main class="cms-main">
        <section v-if="activeTab==='overview'">
          <div class="mb-7 flex flex-wrap items-end justify-between gap-3"><div><p class="cms-eyebrow">DASHBOARD</p><h1 class="cms-heading">ภาพรวมเว็บไซต์</h1><p class="cms-sub">จัดการเว็บไซต์ของคุณได้จากที่เดียว</p></div><button class="cms-primary" @click="newPage"><Plus :size="16"/> สร้างหน้าใหม่</button></div>
          <div class="grid gap-4 sm:grid-cols-3"><div class="cms-stat"><FileText/><strong>{{pages.length}}</strong><span>หน้าเว็บทั้งหมด</span></div><div class="cms-stat"><Globe/><strong>{{pages.filter(p=>p.status==='published').length}}</strong><span>เผยแพร่แล้ว</span></div><div class="cms-stat"><Images/><strong>Google Drive</strong><span>พื้นที่เก็บรูปภาพ</span></div></div>
          <div class="cms-panel mt-6"><h2 class="cms-panel-title">หน้าเว็บล่าสุด</h2><div v-for="p in pages.slice(0,5)" :key="p.id" class="cms-list-row"><div class="cms-file-icon"><FileText :size="17"/></div><div class="min-w-0 flex-1"><p class="truncate text-sm font-medium text-white">{{p.title}}</p><p class="text-xs text-slate-500">/{{p.slug}}</p></div><span class="cms-status" :class="p.status==='published'?'published':''">{{p.status==='published'?'เผยแพร่':'ฉบับร่าง'}}</span><button class="cms-quiet" @click="openPage(p)">แก้ไข</button></div></div>
        </section>
        <section v-else-if="activeTab==='pages'">
          <div class="mb-7 flex flex-wrap items-end justify-between gap-3"><div><p class="cms-eyebrow">CONTENT</p><h1 class="cms-heading">จัดการหน้าเว็บไซต์</h1><p class="cms-sub">สร้างและจัดการหน้าเว็บทั้งหมด</p></div><button class="cms-primary" @click="newPage"><Plus :size="16"/> สร้างหน้าใหม่</button></div>
          <div class="cms-panel"><div v-if="!pages.length" class="py-14 text-center"><FileText class="mx-auto mb-3 text-slate-600" :size="34"/><p class="font-medium text-white">ยังไม่มีหน้าเว็บไซต์</p><p class="mt-1 text-sm text-slate-500">เริ่มต้นสร้างหน้าแรกของคุณได้เลย</p><button class="cms-primary mt-5" @click="newPage"><Plus :size="16"/> สร้างหน้าแรก</button></div><div v-for="p in pages" :key="p.id" class="cms-list-row"><div class="cms-file-icon"><FileText :size="17"/></div><div class="min-w-0 flex-1"><p class="truncate text-sm font-medium text-white">{{p.title}}</p><p class="text-xs text-slate-500">/{{p.slug}} · {{templates.find(t=>t.id===p.template_key)?.name || 'Custom'}}</p></div><span class="cms-status" :class="p.status==='published'?'published':''">{{p.status==='published'?'เผยแพร่':'ฉบับร่าง'}}</span><button class="cms-quiet" @click="openPage(p)">แก้ไข</button><button class="cms-icon-btn danger" @click="deletePage(p)"><Trash2 :size="15"/></button></div></div>
        </section>
        <section v-else-if="activeTab==='templates'">
          <p class="cms-eyebrow">DESIGN LIBRARY</p><h1 class="cms-heading">เลือกเทมเพลตเว็บไซต์</h1><p class="cms-sub mb-7">เริ่มต้นจากดีไซน์สำเร็จรูป แล้วปรับแต่งให้เป็นสไตล์ของคุณ</p>
          <div class="grid gap-5 sm:grid-cols-2 xl:grid-cols-3"><article v-for="t in templates" :key="t.id" class="cms-template"><div class="cms-template-preview" :style="{'--template-color':t.color}"><div class="flex items-center justify-between"><span class="text-[10px] font-bold tracking-widest text-white/80">{{site.site_name.toUpperCase()}}</span><span class="text-[9px] text-white/60">HOME　 ABOUT　 CONTACT</span></div><div class="mt-9 max-w-[80%]"><div class="mb-2 h-1 w-8 rounded bg-white/60"></div><h3 class="text-xl font-bold leading-tight text-white">{{t.hero}}</h3><p class="mt-2 text-[9px] leading-4 text-white/70">{{t.sub}}</p><div class="mt-4 inline-block rounded bg-white px-3 py-1 text-[9px] font-semibold" :style="{color:t.color}">Explore</div></div></div><div class="flex items-center justify-between p-4"><div><p class="font-semibold text-white">{{t.name}}</p><p class="mt-1 text-xs text-slate-500">{{t.category}} · {{t.description}}</p></div><button class="cms-outline" @click="useTemplate(t)">ใช้เทมเพลต</button></div></article></div>
        </section>
        <section v-else-if="activeTab==='editor'">
          <div class="mb-5 flex flex-wrap items-center justify-between gap-3"><div><p class="cms-eyebrow">VISUAL EDITOR</p><h1 class="cms-heading">แก้ไขเว็บไซต์</h1></div><div class="flex gap-2"><button class="cms-outline" @click="activeTab='pages'">กลับ</button><button class="cms-primary" @click="savePage" :disabled="loading"><Save :size="15"/> บันทึก</button></div></div>
          <div v-if="selectedPage" class="grid gap-5 xl:grid-cols-[minmax(0,1fr)_320px]">
            <div class="cms-panel">
              <div class="mb-4 flex items-center justify-between"><div class="flex items-center gap-2 text-sm font-medium text-white"><Monitor :size="16"/> ตัวแก้ไขหน้าเว็บ</div><div class="flex items-center gap-2 text-xs text-slate-500"><Smartphone :size="14"/> Responsive Preview</div></div>
              <div class="mb-4 grid gap-3 sm:grid-cols-2"><label class="cms-label">ชื่อหน้า<input v-model="selectedPage.title" class="cms-input"/></label><label class="cms-label">URL Slug<input v-model="selectedPage.slug" class="cms-input"/></label></div>
              <div class="cms-preview" :style="{'--site-color':template.color}">
                <div class="cms-preview-nav"><strong>{{site.site_name}}</strong><span>หน้าแรก　 เกี่ยวกับเรา　 ติดต่อ</span></div>
                <div v-for="(block,i) in previewBlocks" :key="i" class="cms-preview-block">
                  <div v-if="block.type==='hero'" class="cms-preview-hero" :style="block.image?{backgroundImage:'linear-gradient(90deg,rgba(0,0,0,.7),rgba(0,0,0,.15)),url('+block.image+')'}:{}"><h2>{{block.title}}</h2><p>{{block.text}}</p><span>{{block.button}}</span></div>
                  <div v-else-if="block.type==='image'" class="p-6 text-center"><img v-if="block.image" :src="block.image" class="mx-auto max-h-52 rounded-xl object-cover"/><h3 class="mt-3 font-semibold">{{block.title}}</h3></div>
                  <div v-else class="px-8 py-8 text-center"><h3 class="text-xl font-bold text-slate-900">{{block.title}}</h3><p class="mx-auto mt-3 max-w-lg text-sm leading-6 text-slate-600">{{block.text}}</p><button v-if="block.type==='cta'" class="mt-4 rounded-lg px-5 py-2 text-sm text-white" :style="{background:template.color}">{{block.button}}</button></div>
                </div>
              </div>
              <div class="mt-5 flex flex-wrap gap-2"><button v-for="b in [{id:'hero',label:'Hero Section',icon:Type},{id:'text',label:'ข้อความ',icon:AlignLeft},{id:'image',label:'รูปภาพ',icon:ImageIcon},{id:'cta',label:'Call to Action',icon:ExternalLink}]" :key="b.id" class="cms-add-block" @click="addBlock(b.id)"><Plus :size="14"/>{{b.label}}</button></div>
            </div>
            <aside class="cms-panel h-fit"><h3 class="cms-panel-title">ตั้งค่าบล็อกเนื้อหา</h3><p class="mb-4 text-xs text-slate-500">แก้ไขข้อความและรูปภาพในแต่ละส่วน</p>
              <div v-for="(block,i) in previewBlocks" :key="i" class="cms-block-editor"><div class="mb-3 flex items-center justify-between"><span class="text-xs font-semibold uppercase text-violet-300">{{block.type}} #{{i+1}}</span><div class="flex gap-1"><button class="cms-icon-btn" @click="moveBlock(i,-1)"><GripVertical :size="14"/></button><button class="cms-icon-btn danger" @click="removeBlock(i)"><Trash2 :size="14"/></button></div></div><label class="cms-label">หัวข้อ<input v-model="block.title" class="cms-input"/></label><label v-if="block.type!=='image'" class="cms-label mt-3">รายละเอียด<textarea v-model="block.text" rows="3" class="cms-input"></textarea></label><label v-if="block.button!==undefined" class="cms-label mt-3">ข้อความปุ่ม<input v-model="block.button" class="cms-input"/></label><div v-if="block.type==='hero'||block.type==='image'" class="mt-3"><img v-if="block.image" :src="block.image" class="mb-2 h-20 w-full rounded-lg object-cover"/><label class="cms-upload"><Upload :size="14"/>{{uploading?'กำลังอัปโหลด...':'อัปโหลดรูปภาพ'}}<input type="file" accept="image/*" class="hidden" :disabled="uploading" @change="uploadImage($event,block)"/></label></div></div>
              <label class="cms-label mt-4">สถานะ<select v-model="selectedPage.status" class="cms-input"><option value="draft">ฉบับร่าง</option><option value="published">เผยแพร่</option></select></label>
            </aside>
          </div><div v-else class="cms-panel py-12 text-center text-slate-400">เลือกหน้าเว็บหรือสร้างหน้าใหม่เพื่อเริ่มแก้ไข</div>
        </section>
        <section v-else-if="activeTab==='media'"><p class="cms-eyebrow">MEDIA LIBRARY</p><h1 class="cms-heading">คลังรูปภาพ</h1><p class="cms-sub mb-7">ไฟล์รูปภาพจะถูกจัดเก็บใน Google Drive</p><div class="cms-panel"><label class="cms-upload inline-flex"><Upload :size="16"/>{{uploading?'กำลังอัปโหลด...':'อัปโหลดรูปภาพไปยัง Google Drive'}}<input type="file" accept="image/*" class="hidden" :disabled="uploading" @change="uploadImage($event)"/></label><p class="mt-3 text-xs text-slate-500">รองรับ JPG, PNG, WEBP ขนาดไม่เกิน 5 MB · Folder ID: {{driveFolder}}</p><div v-if="site.logo_url" class="mt-6"><p class="mb-2 text-xs text-slate-400">โลโก้เว็บไซต์</p><img :src="site.logo_url" class="max-h-32 rounded-xl"/></div></div></section>
        <section v-else-if="activeTab==='settings'"><p class="cms-eyebrow">SITE CONFIGURATION</p><h1 class="cms-heading">ตั้งค่าเว็บไซต์</h1><p class="cms-sub mb-7">กำหนดข้อมูลพื้นฐานและอัตลักษณ์ของเว็บไซต์</p><div class="cms-panel max-w-2xl space-y-4"><label class="cms-label">ชื่อเว็บไซต์<input v-model="site.site_name" class="cms-input"/></label><label class="cms-label">คำอธิบายเว็บไซต์<textarea v-model="site.description" rows="3" class="cms-input"></textarea></label><label class="cms-label">สีหลักของเว็บไซต์<div class="flex items-center gap-3"><input v-model="site.primary_color" type="color" class="h-10 w-14 rounded-lg border-0 bg-transparent"/><input v-model="site.primary_color" class="cms-input"/></div></label><label class="cms-label">โลโก้เว็บไซต์<input :value="site.logo_url" readonly class="cms-input" placeholder="อัปโหลดผ่านคลังรูปภาพ"/></label><button class="cms-primary" @click="saveSettings"><Save :size="15"/> บันทึกการตั้งค่า</button></div></section>
        <div v-if="message" class="cms-toast">{{message}}</div>
      </main>
    </div>
  </div>
</template>
