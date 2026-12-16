// Renderer: Chromium (Playwright) rysuje klatki → FFmpeg.
// node render.mjs --out file.mp4 --from 0 --to 88.85 --s 1 --hook H3 --nocap --workers 4 --stills 1,2.5 --crf 14
import { createRequire } from 'node:module';
const req = createRequire(import.meta.url);
let pw; try { pw = req('playwright'); } catch { pw = req(req.resolve('playwright', { paths: (process.env.NODE_PATH || '').split(':').concat(['/opt/node-tools/node_modules']) })); }
const { chromium } = pw;
import { spawn } from 'node:child_process';
import path from 'node:path'; import fs from 'node:fs'; import os from 'node:os';
const args = Object.fromEntries(process.argv.slice(2).reduce((a, v, i, arr) => { if (v.startsWith('--')) a.push([v.slice(2), arr[i + 1] && !arr[i + 1].startsWith('--') ? arr[i + 1] : true]); return a; }, []));
const FPS = 30, S = Number(args.s || 1), from = Number(args.from || 0), to = Number(args.to || 145.02);
const opt = { hook: args.hook || "A", captions: !args.nocap, noProgress: !!args.noprogress, cover: !!args.cover };
const dir = path.dirname(new URL(import.meta.url).pathname);
const url = `file://${dir}/index.html?s=${S}`;
async function page(browser) {
  const p = await browser.newPage({ viewport: { width: 1080 * S, height: 1920 * S } });
  await p.goto(url); await p.evaluate(() => window.ready);
  return p;
}
async function grab(p, t) {
  await p.evaluate(async ([t, o]) => { await window.draw(t, o); }, [t, opt]);
  return p.screenshot({ type: 'png', clip: { x: 0, y: 0, width: 1080 * S, height: 1920 * S } });
}
const browser = await chromium.launch({ args: ['--disable-gpu-vsync'] });
if (args.stills) {
  const p = await page(browser); fs.mkdirSync(args.out, { recursive: true });
  for (const t of String(args.stills).split(',').map(Number)) fs.writeFileSync(path.join(args.out, `t${t.toFixed(2)}.png`), await grab(p, t));
  await browser.close(); process.exit(0);
}
const N = Math.round((to - from) * FPS), workers = Number(args.workers || Math.min(4, os.cpus().length));
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'rnd-'));
const chunk = Math.ceil(N / workers); const t0 = Date.now(); let done = 0;
await Promise.all([...Array(workers).keys()].map(async w => {
  const a = w * chunk, b = Math.min(N, a + chunk); if (a >= b) return;
  const p = await page(browser);
  const ff = spawn('ffmpeg', ['-v', 'error', '-y', '-f', 'image2pipe', '-framerate', String(FPS), '-i', '-',
    '-c:v', 'libx264', '-preset', 'slow', '-crf', String(args.crf || 10), '-pix_fmt', 'yuv420p',
    '-color_primaries', 'bt709', '-color_trc', 'bt709', '-colorspace', 'bt709', path.join(tmp, `c${w}.mp4`)], { stdio: ['pipe', 'inherit', 'inherit'] });
  for (let i = a; i < b; i++) {
    const buf = await grab(p, from + i / FPS);
    if (!ff.stdin.write(buf)) await new Promise(r => ff.stdin.once('drain', r));
    if (++done % 150 === 0) console.log(`${done}/${N} ${((Date.now() - t0) / 1000).toFixed(0)}s`);
  }
  ff.stdin.end(); await new Promise(r => ff.on('close', r));
}));
await browser.close();
const list = path.join(tmp, 'list.txt');
fs.writeFileSync(list, [...Array(workers).keys()].filter(w => fs.existsSync(path.join(tmp, `c${w}.mp4`))).map(w => `file '${path.join(tmp, `c${w}.mp4`)}'`).join('\n'));
await new Promise(r => spawn('ffmpeg', ['-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', list, '-c', 'copy', args.out], { stdio: 'inherit' }).on('close', r));
console.log('done', args.out, ((Date.now() - t0) / 1000).toFixed(0) + 's');
