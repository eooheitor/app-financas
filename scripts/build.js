#!/usr/bin/env node
// scripts/build.js
// Roda no build da Vercel — injeta as env vars no HTML e grava em /public/index.html

const fs = require('fs');
const path = require('path');

const SUPABASE_URL = process.env.SUPABASE_URL;
const SUPABASE_ANON_KEY = process.env.SUPABASE_ANON_KEY;

if (!SUPABASE_URL || !SUPABASE_ANON_KEY) {
  console.error('❌ ERRO: Variáveis de ambiente SUPABASE_URL e SUPABASE_ANON_KEY não definidas.');
  console.error('   Configure-as em: Vercel → Project → Settings → Environment Variables');
  process.exit(1);
}

const templatePath = path.join(__dirname, '../public/index.html.template');
const outputPath   = path.join(__dirname, '../public/index.html');

let html = fs.readFileSync(templatePath, 'utf8');

html = html
  .replace(/__SUPABASE_URL__/g,      SUPABASE_URL)
  .replace(/__SUPABASE_ANON_KEY__/g, SUPABASE_ANON_KEY);

fs.writeFileSync(outputPath, html, 'utf8');

console.log('✅ index.html gerado com sucesso.');
console.log(`   SUPABASE_URL      → ${SUPABASE_URL}`);
console.log(`   SUPABASE_ANON_KEY → ${SUPABASE_ANON_KEY.slice(0, 20)}...`);
