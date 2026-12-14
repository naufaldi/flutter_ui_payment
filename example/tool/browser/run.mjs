import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { createReadStream } from 'node:fs';
import { mkdir, mkdtemp, stat } from 'node:fs/promises';
import { createServer } from 'node:http';
import { once } from 'node:events';
import { extname, resolve, sep } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';
import { chromium } from 'playwright';

const { values } = parseArgs({ options: {
  chrome: { type: 'string' },
  output: { type: 'string' },
  scenario: { type: 'string' },
} });
const example = fileURLToPath(new URL('../../', import.meta.url));
const builds = resolve(example, 'build/browser-proof');
const cwd = process.env.INIT_CWD ?? process.cwd();
const scenario = values.scenario ? pathToFileURL(resolve(cwd, values.scenario))
  : new URL('tap-targets.mjs', import.meta.url);
const { default: run } = await import(scenario);
await mkdir(builds, { recursive: true });
const output = values.output ? resolve(cwd, values.output) : await mkdtemp(`${builds}${sep}run-`);
if (values.output) {
  await mkdir(resolve(output, '..'), { recursive: true });
  await mkdir(output); // Refuse to mix fresh evidence with a previous run.
}
const web = resolve(builds, 'web');

const build = spawnSync('flutter', [
  'build', 'web', '--no-web-resources-cdn', '--no-wasm-dry-run',
  '--dart-define=GALLERY_BROWSER_PROOF=true', '--output=build/browser-proof/web',
], { cwd: example, stdio: 'inherit', shell: process.platform === 'win32' });
if (build.error) throw build.error;
if (build.status !== 0) throw new Error(`Flutter build failed: ${build.signal ?? build.status}`);
const digest = createHash('sha256');
for await (const chunk of createReadStream(resolve(web, 'main.dart.js'))) digest.update(chunk);
console.log(`Bundle SHA-256: ${digest.digest('hex')}\nEvidence: ${output}`);

const mime = {
  '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json',
  '.wasm': 'application/wasm', '.png': 'image/png', '.ttf': 'font/ttf',
  '.otf': 'font/otf', '.woff2': 'font/woff2',
};
const server = createServer(async (request, response) => {
  try {
    const pathname = decodeURIComponent(new URL(request.url, 'http://localhost').pathname);
    const file = resolve(web, `.${pathname === '/' ? '/index.html' : pathname}`);
    if (!file.startsWith(`${web}${sep}`) || !(await stat(file)).isFile()) {
      response.writeHead(404).end();
      return;
    }
    response.writeHead(200, {
      'Content-Type': mime[extname(file)] ?? 'application/octet-stream',
      'Cache-Control': 'no-store',
    });
    createReadStream(file).on('error', (error) => response.destroy(error)).pipe(response);
  } catch {
    response.writeHead(404).end();
  }
});
server.listen(0, '127.0.0.1');
await once(server, 'listening');
try {
  const browser = await chromium.launch({ executablePath: values.chrome && resolve(cwd, values.chrome) });
  try {
    await run({ browser, origin: `http://127.0.0.1:${server.address().port}`, output });
  } finally {
    await browser.close();
  }
} finally {
  await new Promise((done) => {
    server.close(done);
    server.closeAllConnections();
  });
}
