const fs   = require('fs');
const path = require('path');

const envPath = path.join(__dirname, '../.env.local');
if (fs.existsSync(envPath)) {
  fs.readFileSync(envPath, 'utf8')
    .split('\n')
    .forEach(line => {
      const trimmed = line.trim();
      if (!trimmed || trimmed.startsWith('#')) return;
      const eq = trimmed.indexOf('=');
      if (eq === -1) return;
      const key = trimmed.slice(0, eq).trim();
      const val = trimmed.slice(eq + 1).trim().replace(/^["']|["']$/g, '');
      if (!process.env[key]) process.env[key] = val;
    });
}

const SUPABASE_URL      = process.env.SUPABASE_URL;
const SUPABASE_ANON_KEY = process.env.SUPABASE_ANON_KEY;

if (!SUPABASE_URL || !SUPABASE_ANON_KEY) {
  console.error('❌ SUPABASE_URL e SUPABASE_ANON_KEY não definidas no .env.local');
  process.exit(1);
}

const templatePath = path.join(__dirname, '../public/index.html.template');
const outputPath   = path.join(__dirname, '../public/index.html');

let html = fs.readFileSync(templatePath, 'utf8');
html = html
  .replace(/__SUPABASE_URL__/g,      SUPABASE_URL)
  .replace(/__SUPABASE_ANON_KEY__/g, SUPABASE_ANON_KEY);

fs.writeFileSync(outputPath, html, 'utf8');
console.log('✅ index.html gerado! Abrindo em http://localhost:3000');