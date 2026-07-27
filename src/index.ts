import { PrismaClient } from "@prisma/client";

// Singleton do Prisma Client — evita esgotar conexões do pooler do Supabase
// durante hot reload do Next.js em desenvolvimento.
const globalForPrisma = globalThis as unknown as {
  prisma: PrismaClient | undefined;
};

export const prisma = globalForPrisma.prisma ?? new PrismaClient();

if (process.env.NODE_ENV !== "production") {
  globalForPrisma.prisma = prisma;
}

export * from "@prisma/client";
