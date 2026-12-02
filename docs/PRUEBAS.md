# Pruebas

## 2026-12-02

| Comprobacion | Resultado |
|---|---|
| `npx supabase start` | Correcta; PostgreSQL, Auth, REST, Studio y Mailpit iniciados. |
| `npx supabase migration list` | Migracion local `20261202195800` aplicada. |
| `npx supabase gen types typescript --local` | Tipos generados desde PostgreSQL local. |
| `opencode mcp list` | Context7 y Playwright conectados. |
| `npm run typecheck` | Correcta. |
| `npm run lint` | Correcta. |
| `npm run build` | Correcta; aviso no bloqueante de tamano de chunk. |

Pendiente: pruebas de navegador, registro completo contra Auth, recuperacion mediante Mailpit, formulario Edge Function y aislamiento RLS con dos cuentas.
