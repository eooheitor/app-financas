# Finvault v2 — Deploy Seguro (GitHub + Vercel)

## Estrutura do projeto

```
finvault/
├── public/
│   ├── index.html.template   ← HTML com __SUPABASE_URL__ e __SUPABASE_ANON_KEY__
│   ├── manifest.json
│   └── sw.js
├── scripts/
│   └── build.js              ← injeta as env vars no HTML durante o build
├── .env.example              ← modelo seguro para commitar
├── .gitignore                ← exclui .env e o index.html gerado
├── package.json
├── vercel.json               ← configura o build na Vercel
└── supabase-setup.sql        ← SQL para criar as tabelas (rodar UMA vez)
```

**Como funciona:**
- O `index.html.template` tem `__SUPABASE_URL__` e `__SUPABASE_ANON_KEY__` no lugar das chaves
- O `scripts/build.js` roda no deploy da Vercel, lê as env vars e gera o `public/index.html` com os valores reais
- O `index.html` gerado **nunca vai pro GitHub** (está no `.gitignore`)
- As chaves ficam **apenas** nas Environment Variables da Vercel

---

## Passo 1 — Rodar o SQL no Supabase

1. Supabase → **SQL Editor** → New query
2. Cole o conteúdo de `supabase-setup.sql` → **Run ▶**

---

## Passo 2 — Criar repositório no GitHub

```bash
git init
git add .
git commit -m "feat: finvault v2"
git remote add origin https://github.com/SEU_USER/finvault.git
git push -u origin main
```

Confirme que o `public/index.html` **não aparece** no commit
(apenas o `index.html.template` deve estar lá).

---

## Passo 3 — Configurar Environment Variables na Vercel

1. Vercel → seu projeto → **Settings** → **Environment Variables**
2. Adicione as duas variáveis:

| Name | Value |
|------|-------|
| `SUPABASE_URL` | `https://essrtvynhpnhbkjsbghr.supabase.co` |
| `SUPABASE_ANON_KEY` | `eyJhbGciOiJIUzI1NiIs...` (sua chave completa) |

3. Marque os ambientes: ✅ Production ✅ Preview ✅ Development
4. **Save**

---

## Passo 4 — Conectar GitHub à Vercel e fazer deploy

1. Vercel → **Add New Project** → Import do GitHub
2. Selecione o repositório `finvault`
3. A Vercel detecta o `vercel.json` automaticamente
4. Clique em **Deploy**

A Vercel vai rodar `node scripts/build.js`, que injeta as env vars no HTML.
O site gerado nunca expõe as chaves no repositório.

---

## Passo 5 — Configurar URL no Supabase

1. Supabase → **Authentication** → **URL Configuration**
2. **Site URL**: `https://app-financas-eight.vercel.app`
3. **Redirect URLs**:
   - `https://app-financas-eight.vercel.app`
   - `https://app-financas-eight.vercel.app/**`
4. **Save**

---

## Passo 6 — Google OAuth (opcional)

**Google Cloud Console:**
1. APIs & Services → Credentials → OAuth Client ID → Web application
2. Authorized redirect URI:
   `https://essrtvynhpnhbkjsbghr.supabase.co/auth/v1/callback`
3. Copie Client ID e Client Secret

**Supabase → Authentication → Providers → Google → Enable → cole → Save**

---

## 🔒 Por que isso é seguro?

- As chaves **nunca entram no Git**
- O `index.html` com valores reais só existe no servidor da Vercel após o build
- Qualquer colaborador que clonar o repo precisa das env vars para buildar
- A `anon key` do Supabase é projetada para ser usada no frontend
  (o RLS do PostgreSQL garante que cada usuário só acessa seus dados)
  mas ainda assim a boa prática é não versioná-la
