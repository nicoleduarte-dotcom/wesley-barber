# Wesley Soares Barber — app de gestão

App web (abre no navegador do celular e pode ser instalado na tela inicial) para o Wesley,
barbeiro que atende a domicílio: clientes, agenda, painel de retorno com lembrete por
WhatsApp, rota de viagem, despesas, moto, entregas (Uber/99) e gráficos.

- **Link do app:** https://nicoleduarte-dotcom.github.io/wesley-barber/
- **Publicação:** automática. Cada alteração na branch `main` é publicada em 1 a 2 minutos
  pelo GitHub Actions (`.github/workflows/pages.yml`).
- **Dados:** Supabase (login por e-mail e senha). Sem Supabase configurado, o app funciona em
  "modo deste aparelho" (dados só no navegador, com backup em arquivo nos Ajustes).

## Arquivos

| Arquivo | O que é |
|---|---|
| `index.html` | O app inteiro (telas, cálculos, visual clássico preto/dourado/creme) |
| `config.js` | URL e chave pública (anon) do Supabase |
| `supabase/schema.sql` | Tabela e regras de segurança do banco, para colar no SQL Editor |
| `sw.js`, `manifest.webmanifest`, `icons/` | Instalação na tela inicial e funcionamento sem internet |
| `vendor/supabase.js` | Biblioteca do Supabase (v2.120.1), guardada aqui para abrir offline |

## Como os dados funcionam

Tudo fica na tabela `registros` (uma linha por cliente, atendimento, despesa, entrega e a
configuração). Cada linha pertence ao usuário que a criou, e as regras RLS só deixam cada um
ver e mudar o que é seu. O celular guarda uma cópia para abrir rápido; o que for feito sem
internet entra numa fila e é enviado sozinho quando o sinal voltar.

## Configuração (uma vez só)

1. **GitHub Pages:** Settings > Pages > Source: **GitHub Actions**.
2. **Supabase:** criar projeto; rodar `supabase/schema.sql` no SQL Editor; em
   Authentication > Sign In / Providers, desligar "Allow new users to sign up"; em
   Authentication > Users, "Add user" com o e-mail e a senha do Wesley (marcar
   "Auto Confirm User"); em Authentication > URL Configuration, pôr o link do app como
   Site URL. Copiar a Project URL e a chave anon para o `config.js`.
