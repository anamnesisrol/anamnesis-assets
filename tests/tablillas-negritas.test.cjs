const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const test = require('node:test');

const root = path.join(__dirname,'..');
const scriptPath = process.env.BOLD_SCRIPT || path.join(root,'js/negritas-de-dialogo.js');

test('el script de Foroactivo solo colorea las negritas del post, no las de la tablilla', () => {
  const roots = ['atb','expd','fxa-accepted','asp-spotify','sbu-baul','am-phone','[data-ana-no-dialogue-color]','blockquote'];
  for (const dark of [false,true]) {
    const outcomes = [];
    function bold(ancestor) {
      return {
        closest(selector) {
          return ancestor && selector.split(',').map(v=>v.trim()).includes(ancestor) ? {} : null;
        },
        style: {setProperty(...args) { outcomes.push([ancestor,...args]); }},
      };
    }
    const content = {querySelectorAll: () => [bold(null), ...roots.map(r=>bold(r[0]==='[' || r==='blockquote' ? r : '.'+r))]};
    const profile = {querySelectorAll: () => [{getAttribute: () => '/u6'}]};
    const post = {querySelector: () => profile, querySelectorAll: () => [content]};
    vm.runInNewContext(fs.readFileSync(scriptPath,'utf8'),{
      document:{readyState:'complete', documentElement:{}, querySelectorAll:()=>[post]},
      window:{matchMedia:()=>({addEventListener(){}})},
      MutationObserver:class { observe(){} },
      getComputedStyle:()=>({getPropertyValue:()=>dark?'#1b1b1d':'#eee4db'}),
    });
    assert.deepEqual(outcomes, [[null,'color',dark?'#BE9CC9':'#B38AB9','important']]);
  }
});

test('el fondo oscuro predeterminado del móvil no invalida fotos en línea', () => {
  const css = fs.readFileSync(path.join(root,'css/tablillas.css'),'utf8');
  const dark = css.split('Modo oscuro: papel mate, sin brillos degradados').at(-1);
  assert.match(dark,/\.am-maxi-lock,.am-maxi-home/);
  assert.match(dark, /background-image:none;/);
  assert.doesNotMatch(dark,/\.am-(?:maxi-(?:lock|home)|phone-screen).*\{.*background(?:-image)?:[^;}]*!important/);
});
