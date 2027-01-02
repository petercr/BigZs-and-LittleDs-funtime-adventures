// Puts the .wgsl files into shader.blood, because Blood can't read files into a program: sky.wgsl becomes SKY_WGSL. With
// --check it only looks whether that was done.
import fs from 'node:fs';
import path from 'node:path';

const here = import.meta.dirname, to = path.join(here, 'shader.blood');
const stop = (why) => { console.error(why); process.exit(1); };
const files = fs.readdirSync(here).filter((f) => f.endsWith('.wgsl')).sort();
let text = '/// Made by make-shader.mjs from the .wgsl files. Change those, not this one.\nnamespace plain\n';
// Every game carries these texts. These are read by people in their own files, so they go without comments and indents.
const LEAN = ['harm.wgsl', 'surf.wgsl'];
const lean = (wgsl) => wgsl.split('\n').map((l) => l.replace(/\/\/.*$/, '').trim()).filter(Boolean).join('\n') + '\n';
for (const f of files) {
  const whole = fs.readFileSync(path.join(here, f), 'utf8'), wgsl = LEAN.includes(f) ? lean(whole) : whole;
  if (wgsl.includes('"#')) stop(`${f} has "# in it, which ends a text in Blood. Write it another way.`);
  text += `\npub const ${f.replace('.wgsl', '').toUpperCase()}_WGSL: str = r#"${wgsl}"#\n`;
}
if (!process.argv.includes('--check')) fs.writeFileSync(to, text);
else if (!fs.existsSync(to) || fs.readFileSync(to, 'utf8') !== text) stop('kit/plain/shader.blood is older than the .wgsl files. Run: node kit/plain/make-shader.mjs');
