import type { FastifyReply, FastifyRequest } from "fastify";
import jwt from "jsonwebtoken";

export type AuthUser = { userId: string; email: string };

declare module "fastify" {
  interface FastifyRequest {
    user?: AuthUser;
  }
}

export function signAccessToken(payload: AuthUser) {
  const secret = process.env.JWT_ACCESS_SECRET;
  if (!secret) throw new Error("JWT_ACCESS_SECRET missing");
  return jwt.sign(payload, secret, { expiresIn: process.env.ACCESS_TOKEN_TTL || "15m" });
}

export function signRefreshToken(payload: AuthUser) {
  const secret = process.env.JWT_REFRESH_SECRET;
  if (!secret) throw new Error("JWT_REFRESH_SECRET missing");
  const days = Number(process.env.REFRESH_TOKEN_TTL_DAYS || "30");
  return jwt.sign(payload, secret, { expiresIn: `${days}d` });
}

export function verifyRefreshToken(token: string): AuthUser {
  const secret = process.env.JWT_REFRESH_SECRET;
  if (!secret) throw new Error("JWT_REFRESH_SECRET missing");
  return jwt.verify(token, secret) as AuthUser;
}

export async function requireAuth(request: FastifyRequest, reply: FastifyReply) {
  const header = request.headers.authorization;
  if (!header?.startsWith("Bearer ")) {
    return reply.code(401).send({ error: "missing_token" });
  }
  const token = header.slice("Bearer ".length);
  try {
    const secret = process.env.JWT_ACCESS_SECRET;
    if (!secret) throw new Error("JWT_ACCESS_SECRET missing");
    const payload = jwt.verify(token, secret) as AuthUser;
    request.user = { userId: payload.userId, email: payload.email };
  } catch {
    return reply.code(401).send({ error: "invalid_token" });
  }
}
