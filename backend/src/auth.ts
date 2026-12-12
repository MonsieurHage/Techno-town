import type { FastifyInstance } from "fastify";
import { z } from "zod";
import argon2 from "argon2";
import crypto from "crypto";
import { query } from "./db.js";
import { requireAuth, signAccessToken, signRefreshToken, verifyRefreshToken } from "./middleware.js";

const RegisterSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
  displayName: z.string().min(1).max(60).optional(),
  birthYear: z.number().int().min(1900).max(2100).optional(),
});

const LoginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1),
});

function hashToken(token: string) {
  return crypto.createHash("sha256").update(token).digest("hex");
}

export async function registerAuthRoutes(app: FastifyInstance) {
  app.post("/auth/register", async (request, reply) => {
    const parsed = RegisterSchema.safeParse(request.body);
    if (!parsed.success) return reply.code(400).send({ error: "invalid_body", details: parsed.error.flatten() });
    const { email, password, displayName, birthYear } = parsed.data;
    const emailNorm = email.trim().toLowerCase();

    const existing = await query("SELECT id FROM users WHERE email=$1", [emailNorm]);
    if (existing.rowCount && existing.rowCount > 0) return reply.code(409).send({ error: "email_already_used" });

    const passwordHash = await argon2.hash(password);
    const userRes = await query(
      "INSERT INTO users (email, password_hash, display_name, birth_year) VALUES ($1,$2,$3,$4) RETURNING id, email, display_name",
      [emailNorm, passwordHash, displayName ?? null, birthYear ?? null]
    );
    const user = userRes.rows[0];
    await query("INSERT INTO user_profiles (user_id, chosen_level) VALUES ($1,$2) ON CONFLICT (user_id) DO NOTHING", [user.id, "5e"]);
    await query("INSERT INTO saves (user_id, save_version, payload_json) VALUES ($1,1,$2::jsonb) ON CONFLICT (user_id) DO NOTHING", [user.id, JSON.stringify({ profile: { displayName: displayName ?? "Ingénieur·e", chosenLevel: "5e" }, inventory: [], missions: [] })]);

    const accessToken = signAccessToken({ userId: user.id, email: user.email });
    const refreshToken = signRefreshToken({ userId: user.id, email: user.email });
    const expiresAt = new Date(Date.now() + Number(process.env.REFRESH_TOKEN_TTL_DAYS || "30") * 24 * 3600 * 1000);
    await query("INSERT INTO refresh_tokens (user_id, token_hash, expires_at) VALUES ($1,$2,$3)", [user.id, hashToken(refreshToken), expiresAt.toISOString()]);

    return reply.code(201).send({
      accessToken,
      refreshToken,
      user: { id: user.id, email: user.email, displayName: user.display_name ?? displayName ?? null }
    });
  });

  app.post("/auth/login", async (request, reply) => {
    const parsed = LoginSchema.safeParse(request.body);
    if (!parsed.success) return reply.code(400).send({ error: "invalid_body" });
    const emailNorm = parsed.data.email.trim().toLowerCase();
    const res = await query("SELECT id, email, password_hash, display_name FROM users WHERE email=$1", [emailNorm]);
    if (res.rowCount === 0) return reply.code(401).send({ error: "invalid_credentials" });
    const user = res.rows[0];
    const ok = await argon2.verify(user.password_hash, parsed.data.password);
    if (!ok) return reply.code(401).send({ error: "invalid_credentials" });

    const accessToken = signAccessToken({ userId: user.id, email: user.email });
    const refreshToken = signRefreshToken({ userId: user.id, email: user.email });
    const expiresAt = new Date(Date.now() + Number(process.env.REFRESH_TOKEN_TTL_DAYS || "30") * 24 * 3600 * 1000);
    await query("INSERT INTO refresh_tokens (user_id, token_hash, expires_at) VALUES ($1,$2,$3)", [user.id, hashToken(refreshToken), expiresAt.toISOString()]);

    return reply.send({ accessToken, refreshToken, user: { id: user.id, email: user.email, displayName: user.display_name } });
  });

  app.post("/auth/refresh", async (request, reply) => {
    const body = z.object({ refreshToken: z.string().min(10) }).safeParse(request.body);
    if (!body.success) return reply.code(400).send({ error: "invalid_body" });
    try {
      const payload = verifyRefreshToken(body.data.refreshToken);
      const tokenHash = hashToken(body.data.refreshToken);
      const found = await query(
        "SELECT id, user_id FROM refresh_tokens WHERE token_hash=$1 AND revoked_at IS NULL AND expires_at > now()",
        [tokenHash]
      );
      if (found.rowCount === 0) return reply.code(401).send({ error: "invalid_refresh_token" });
      await query("UPDATE refresh_tokens SET revoked_at=now() WHERE id=$1", [found.rows[0].id]);

      const accessToken = signAccessToken({ userId: payload.userId, email: payload.email });
      const refreshToken = signRefreshToken({ userId: payload.userId, email: payload.email });
      const expiresAt = new Date(Date.now() + Number(process.env.REFRESH_TOKEN_TTL_DAYS || "30") * 24 * 3600 * 1000);
      await query("INSERT INTO refresh_tokens (user_id, token_hash, expires_at) VALUES ($1,$2,$3)", [payload.userId, hashToken(refreshToken), expiresAt.toISOString()]);
      return reply.send({ accessToken, refreshToken });
    } catch {
      return reply.code(401).send({ error: "invalid_refresh_token" });
    }
  });

  app.post("/auth/logout", async (request, reply) => {
    const body = z.object({ refreshToken: z.string().min(10) }).safeParse(request.body);
    if (!body.success) return reply.code(400).send({ error: "invalid_body" });
    await query("UPDATE refresh_tokens SET revoked_at=now() WHERE token_hash=$1 AND revoked_at IS NULL", [hashToken(body.data.refreshToken)]);
    return reply.send({ ok: true });
  });

  app.get("/me", { preHandler: requireAuth }, async (request, reply) => {
    const userId = request.user!.userId;
    const res = await query(
      `SELECT u.id, u.email, u.display_name, p.chosen_level, p.avatar_preset
       FROM users u LEFT JOIN user_profiles p ON p.user_id = u.id WHERE u.id=$1`,
      [userId]
    );
    if (res.rowCount === 0) return reply.code(404).send({ error: "not_found" });
    const row = res.rows[0];
    return reply.send({ id: row.id, email: row.email, displayName: row.display_name, chosenLevel: row.chosen_level, avatarPreset: row.avatar_preset });
  });

  app.patch("/me", { preHandler: requireAuth }, async (request, reply) => {
    const body = z.object({
      chosenLevel: z.enum(["5e", "4e", "3e"]).optional(),
      displayName: z.string().min(1).max(60).optional(),
      avatarPreset: z.string().max(60).optional(),
    }).safeParse(request.body);
    if (!body.success) return reply.code(400).send({ error: "invalid_body", details: body.error.flatten() });
    const userId = request.user!.userId;
    if (body.data.displayName !== undefined) {
      await query("UPDATE users SET display_name=$2, updated_at=now() WHERE id=$1", [userId, body.data.displayName]);
    }
    if (body.data.chosenLevel !== undefined || body.data.avatarPreset !== undefined) {
      await query(
        `INSERT INTO user_profiles (user_id, chosen_level, avatar_preset)
         VALUES ($1, COALESCE($2,'5e'), $3)
         ON CONFLICT (user_id) DO UPDATE SET
           chosen_level = COALESCE($2, user_profiles.chosen_level),
           avatar_preset = COALESCE($3, user_profiles.avatar_preset),
           updated_at = now()`,
        [userId, body.data.chosenLevel ?? null, body.data.avatarPreset ?? null]
      );
    }
    return reply.send({ ok: true });
  });
}
