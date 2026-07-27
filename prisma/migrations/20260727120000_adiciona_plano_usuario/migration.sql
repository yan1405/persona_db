-- Tarefa 10 (D-012, seção 9 do CLAUDE.md): plano de assinatura por usuário.
-- Migração escrita à mão e aplicada via "prisma migrate deploy" porque a
-- shadow database do Prisma não tem a extensão pgvector habilitada (a
-- migração init usa vector(768)) — mesmo motivo documentado no cabeçalho
-- do schema.prisma para não usar a preview feature postgresqlExtensions.

CREATE TYPE "Plan" AS ENUM ('FREE', 'PRO', 'PREMIUM', 'BUSINESS');

ALTER TABLE "users" ADD COLUMN "plan" "Plan" NOT NULL DEFAULT 'FREE';

-- Defesa em profundidade, no mesmo espírito da migração enable_rls: a
-- política users_update_own permite ao role "authenticated" (Supabase
-- client direto) editar a própria linha — sem isto, um usuário poderia
-- se auto-promover a PREMIUM por fora das API routes. Restringe o UPDATE
-- do role às colunas de perfil editáveis; "plan" (e "email", que muda só
-- via Supabase Auth) ficam de fora. O Prisma conecta com a role dona do
-- banco e não é afetado.
REVOKE UPDATE ON TABLE "users" FROM authenticated;
GRANT UPDATE ("name", "fullName", "reminderTime", "reminderEnabled", "marketingOptIn", "updatedAt")
  ON "users" TO authenticated;
