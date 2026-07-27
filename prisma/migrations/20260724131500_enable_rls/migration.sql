-- Habilita Row Level Security em todas as tabelas de dados de usuário
-- (CLAUDE.md, seção 11: "Campos de dados do usuário... devem ser
-- criptografados at-rest" e restrição da seção 13 de proteção de dados).
--
-- Contexto de acesso: hoje toda escrita/leitura passa pelas API routes do
-- Next.js via Prisma, conectado com a role de dono do banco (DATABASE_URL/
-- DIRECT_URL) — essa role NÃO é afetada por RLS (RLS só se aplica a roles
-- não-superuser, como a role "authenticated" do PostgREST/Supabase).
-- Estas políticas são uma camada de defesa em profundidade: garantem que,
-- se alguma tabela vier a ser consultada diretamente via Supabase client
-- (anon/authenticated key) no futuro, cada usuário só enxerga os próprios
-- dados. auth.uid() é a função nativa do Supabase Auth que retorna o uuid
-- do usuário autenticado na sessão atual.

ALTER TABLE "users" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "daily_logs" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "narrative_score_snapshots" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "artifacts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "artifact_source_logs" ENABLE ROW LEVEL SECURITY;

-- users: cada usuário só lê/edita a própria linha de perfil.
-- Sem política de INSERT/DELETE: a criação da linha de perfil acontece no
-- backend (service role) logo após o cadastro no Supabase Auth (Tarefa 3).
CREATE POLICY "users_select_own" ON "users"
  FOR SELECT
  USING (auth.uid()::text = "authUserId");

CREATE POLICY "users_update_own" ON "users"
  FOR UPDATE
  USING (auth.uid()::text = "authUserId")
  WITH CHECK (auth.uid()::text = "authUserId");

-- daily_logs: dono do log via users.authUserId. Cobre o CRUD completo
-- porque a tela 11 (Detalhe de um Log) tem editar/excluir.
CREATE POLICY "daily_logs_select_own" ON "daily_logs"
  FOR SELECT
  USING (EXISTS (
    SELECT 1 FROM "users" u
    WHERE u."id" = "daily_logs"."userId" AND u."authUserId" = auth.uid()::text
  ));

CREATE POLICY "daily_logs_insert_own" ON "daily_logs"
  FOR INSERT
  WITH CHECK (EXISTS (
    SELECT 1 FROM "users" u
    WHERE u."id" = "daily_logs"."userId" AND u."authUserId" = auth.uid()::text
  ));

CREATE POLICY "daily_logs_update_own" ON "daily_logs"
  FOR UPDATE
  USING (EXISTS (
    SELECT 1 FROM "users" u
    WHERE u."id" = "daily_logs"."userId" AND u."authUserId" = auth.uid()::text
  ));

CREATE POLICY "daily_logs_delete_own" ON "daily_logs"
  FOR DELETE
  USING (EXISTS (
    SELECT 1 FROM "users" u
    WHERE u."id" = "daily_logs"."userId" AND u."authUserId" = auth.uid()::text
  ));

-- narrative_score_snapshots: somente leitura para o próprio usuário — os
-- snapshots são calculados e gravados pelo backend (algoritmo do Narrative
-- Score), nunca escritos diretamente pelo usuário.
CREATE POLICY "score_snapshots_select_own" ON "narrative_score_snapshots"
  FOR SELECT
  USING (EXISTS (
    SELECT 1 FROM "users" u
    WHERE u."id" = "narrative_score_snapshots"."userId" AND u."authUserId" = auth.uid()::text
  ));

-- artifacts: leitura e atualização (ex.: confirmar revisão humana, tela 12)
-- pelo dono. Geração (INSERT) acontece no backend via Groq — sem política
-- de INSERT/DELETE para o usuário final.
CREATE POLICY "artifacts_select_own" ON "artifacts"
  FOR SELECT
  USING (EXISTS (
    SELECT 1 FROM "users" u
    WHERE u."id" = "artifacts"."userId" AND u."authUserId" = auth.uid()::text
  ));

CREATE POLICY "artifacts_update_own" ON "artifacts"
  FOR UPDATE
  USING (EXISTS (
    SELECT 1 FROM "users" u
    WHERE u."id" = "artifacts"."userId" AND u."authUserId" = auth.uid()::text
  ));

-- artifact_source_logs: leitura via posse do artefato (rastreabilidade).
CREATE POLICY "artifact_source_logs_select_own" ON "artifact_source_logs"
  FOR SELECT
  USING (EXISTS (
    SELECT 1 FROM "artifacts" a
    JOIN "users" u ON u."id" = a."userId"
    WHERE a."id" = "artifact_source_logs"."artifactId" AND u."authUserId" = auth.uid()::text
  ));
