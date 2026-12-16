import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
const { chromium } = createRequire(import.meta.url)('playwright');

const css = await readFile(new URL('../css/tablillas.css', import.meta.url), 'utf8');
const script = await readFile(process.env.BOLD_SCRIPT || new URL('../js/negritas-de-dialogo.js', import.meta.url), 'utf8');
const browser = await chromium.launch({
  ...(process.env.CHROMIUM_PATH ? { executablePath: process.env.CHROMIUM_PATH } : {}),
  args: ['--no-sandbox'],
});
const image = 'data:image/svg+xml,%3Csvg%20xmlns=%22http://www.w3.org/2000/svg%22%3E%3C/svg%3E';
const protectedClasses = ['atb', 'expd', 'fxa-accepted', 'asp-spotify', 'sbu-baul', 'am-phone'];
const results = [];
try {
  for (const dark of [false, true]) {
    const page = await browser.newPage({viewport: dark ? {width:375,height:800} : {width:1280,height:800}});
    await page.setContent(`<!doctype html><head><style>${css}</style></head><body class="${dark ? 'theme-dark' : ''}">
      <style>body{--bg-main:${dark ? '#1b1b1d' : '#eee4db'};}.post-content{color:#203040;}.brand{color:#bc5071;}</style>
      <div class="am-phone am-phone-maxi">
        <div id="lock" class="am-maxi-lock" style="background-image:url('${image}')"></div>
        <div id="home" class="am-maxi-home" style="background:url('${image}') center/cover no-repeat"></div>
        <div id="default-lock" class="am-maxi-lock"></div>
        <div id="default-home" class="am-maxi-home"></div>
      </div>
      <div class="am-phone am-phone-chat"><div id="custom-chat" class="am-phone-screen" style="background-image:url('${image}')"></div>
        <div class="am-chat-body" id="chat-body" style="background:url('${image}') center/cover no-repeat"></div>
      </div>
      <div class="am-phone" style="--am-wallpaper:url('${image}')"><div id="legacy" class="am-phone-screen"></div></div>
      <div class="post"><div class="postprofile"><a href="/u6">Hazel</a></div><div class="post-content">
        <strong id="dialogue">Diálogo</strong><blockquote><b class="brand protected">Cita</b></blockquote>
        ${protectedClasses.map(cls=>`<div class="${cls}"><strong class="brand protected">Título</strong></div>`).join('')}
        <div data-ana-no-dialogue-color><b class="brand protected" style="color:#bc5071">Color propio</b></div>
      </div></div>
    <script>${script}</script></body>`);
    const state = await page.evaluate(() => ({
      photos: ['lock','home','custom-chat','chat-body','legacy'].map(id=>[id,getComputedStyle(document.getElementById(id)).backgroundImage]),
      defaults: ['default-lock','default-home'].map(id=>getComputedStyle(document.getElementById(id)).backgroundImage),
      dialogue: document.querySelector('#dialogue').style.color,
      protectedColors: Array.from(document.querySelectorAll('.protected')).map(e=>e.style.getPropertyPriority('color')),
    }));
    for (const [id,bg] of state.photos) if (!bg.includes('url(')) results.push(`${dark}: se perdió ${id}`);
    for (const bg of state.defaults) if (dark ? bg !== 'none' : !bg.includes('linear-gradient')) results.push(`${dark}: fondo predeterminado incorrecto`);
    if (state.dialogue !== (dark ? 'rgb(190, 156, 201)' : 'rgb(179, 138, 185)')) results.push(`${dark}: diálogo no conserva el color de Hazel`);
    if (state.protectedColors.some(p=>p)) results.push(`${dark}: negritas invadieron una tablilla`);
    await page.close();
  }
  assert.deepEqual(results,[]);
  console.log('Tablillas: 5 fondos, 2 fondos predeterminados y negritas protegidas en ambos modos.');
} finally { await browser.close(); }
