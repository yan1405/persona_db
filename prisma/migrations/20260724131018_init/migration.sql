-- CreateEnum
CREATE TYPE "LogType" AS ENUM ('TEXTO', 'AUDIO');

-- CreateEnum
CREATE TYPE "ArtifactType" AS ENUM ('STAR');

-- CreateEnum
CREATE TYPE "ArtifactStatus" AS ENUM ('RASCUNHO', 'REVISADO', 'EXPORTADO');

-- CreateTable
CREATE TABLE "users" (
    "id" TEXT NOT NULL,
    "authUserId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "fullName" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "reminderTime" TEXT NOT NULL DEFAULT '19:00',
    "reminderEnabled" BOOLEAN NOT NULL DEFAULT true,
    "termsAcceptedAt" TIMESTAMP(3),
    "marketingOptIn" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "daily_logs" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "type" "LogType" NOT NULL DEFAULT 'TEXTO',
    "title" TEXT,
    "body" TEXT NOT NULL,
    "mediaUrl" TEXT,
    "embedding" vector(768),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "daily_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "narrative_score_snapshots" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "consistencia" DOUBLE PRECISION NOT NULL,
    "coerencia" DOUBLE PRECISION NOT NULL,
    "credibilidade" DOUBLE PRECISION,
    "total" DOUBLE PRECISION NOT NULL,
    "deltaSemanal" DOUBLE PRECISION,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "narrative_score_snapshots_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "artifacts" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "type" "ArtifactType" NOT NULL DEFAULT 'STAR',
    "status" "ArtifactStatus" NOT NULL DEFAULT 'RASCUNHO',
    "prompt" TEXT NOT NULL,
    "content" JSONB NOT NULL,
    "reviewedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "artifacts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "artifact_source_logs" (
    "artifactId" TEXT NOT NULL,
    "dailyLogId" TEXT NOT NULL,

    CONSTRAINT "artifact_source_logs_pkey" PRIMARY KEY ("artifactId","dailyLogId")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_authUserId_key" ON "users"("authUserId");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE INDEX "daily_logs_userId_createdAt_idx" ON "daily_logs"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "narrative_score_snapshots_userId_createdAt_idx" ON "narrative_score_snapshots"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "artifacts_userId_createdAt_idx" ON "artifacts"("userId", "createdAt");

-- AddForeignKey
ALTER TABLE "daily_logs" ADD CONSTRAINT "daily_logs_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "narrative_score_snapshots" ADD CONSTRAINT "narrative_score_snapshots_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "artifacts" ADD CONSTRAINT "artifacts_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "artifact_source_logs" ADD CONSTRAINT "artifact_source_logs_artifactId_fkey" FOREIGN KEY ("artifactId") REFERENCES "artifacts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "artifact_source_logs" ADD CONSTRAINT "artifact_source_logs_dailyLogId_fkey" FOREIGN KEY ("dailyLogId") REFERENCES "daily_logs"("id") ON DELETE CASCADE ON UPDATE CASCADE;
