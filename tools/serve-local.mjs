// Lokalny serwer do pokazow: node tools/serve-local.mjs  ->  http://localhost:8000/pl_PL/
// Wbudowany serwer PHP na Windows obsluguje jedno polaczenie naraz i zawiesza sie na pustych polaczeniach
// przegladarki. Tu Node przyjmuje polaczenia, sam podaje pliki statyczne, a strony przekazuje kolejno do PHP.
// Celowo jeden proces PHP: kilka naraz blokuje sobie na Windows pliki w var/cache (blad 500).
import fs from 'node:fs';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const publicDir = path.join(root, 'public') + path.sep;
const phpBin = process.env.PHP_BIN || path.join(os.homedir(), '.config/herd/bin/php84/php.exe');
const PORT = Number(process.env.PORT || 8000);
const PHP_PORT = PORT + 11;
const TYPES = {
    js: 'text/javascript', css: 'text/css', json: 'application/json', map: 'application/json', svg: 'image/svg+xml', png: 'image/png',
    jpg: 'image/jpeg', jpeg: 'image/jpeg', webp: 'image/webp', gif: 'image/gif', ico: 'image/x-icon', woff: 'font/woff', woff2: 'font/woff2',
};

const php = spawn(phpBin, ['-d', 'memory_limit=1G', '-d', 'max_execution_time=120', '-S', `127.0.0.1:${PHP_PORT}`, '-t', 'public', 'router.php'], { cwd: root, stdio: 'ignore' });
php.on('exit', () => process.exit(1));
process.on('exit', () => php.kill());
process.on('SIGINT', () => process.exit());
process.on('SIGTERM', () => process.exit());

function sendStatic(req, res) {
    if (req.method !== 'GET') return false;
    let file;
    try { file = path.normalize(path.join(publicDir, decodeURIComponent(req.url.split('?')[0]))); } catch { return false; }
    const type = TYPES[path.extname(file).slice(1).toLowerCase()];
    if (!type || !file.startsWith(publicDir) || !fs.statSync(file, { throwIfNoEntry: false })?.isFile()) return false;
    res.writeHead(200, { 'content-type': type, 'cache-control': 'no-cache' });
    fs.createReadStream(file).pipe(res);
    return true;
}

const queue = [];
let busy = false;

function next() {
    const job = busy ? null : queue.shift();
    if (!job) return;
    const { req, res, body } = job;
    if (res.destroyed) { next(); return; } // nikt juz nie czeka na odpowiedz
    busy = true;
    let done = false;
    const free = () => { if (!done) { done = true; busy = false; next(); } };
    const headers = { ...req.headers, connection: 'close', 'content-length': body.length };
    delete headers['transfer-encoding'];
    const upstream = http.request({ host: '127.0.0.1', port: PHP_PORT, method: req.method, path: req.url, headers }, (answer) => {
        // Odpowiedz czytamy zawsze do konca, takze gdy przegladarka sie rozlaczyla - inaczej PHP by utknal.
        const chunks = [];
        answer.on('data', (chunk) => chunks.push(chunk));
        answer.on('end', () => { if (!res.destroyed) { res.writeHead(answer.statusCode, answer.headers); res.end(Buffer.concat(chunks)); } });
        answer.on('close', free);
    });
    upstream.on('error', (error) => {
        if (!res.destroyed && !res.headersSent) { res.writeHead(502, { 'content-type': 'text/plain; charset=utf-8' }); res.end(`Serwer PHP nie odpowiada: ${error.message}`); }
        free();
    });
    upstream.end(body);
}

http.createServer((req, res) => {
    if (sendStatic(req, res)) return;
    const chunks = [];
    req.on('data', (chunk) => chunks.push(chunk));
    req.on('end', () => { queue.push({ req, res, body: Buffer.concat(chunks) }); next(); });
}).listen(PORT, 'localhost', () => console.log(`Sklep: http://localhost:${PORT}/pl_PL/`));
