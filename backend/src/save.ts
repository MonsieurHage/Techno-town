import type { FastifyInstance } from "fastify";
import { z } from "zod";
import { query } from "./db.js";
import { requireAuth } from "./middleware.js";

export async function registerSaveRoutes(app: FastifyInstance) {
  app.get("/save", { preHandler: requireAuth }, async (request, reply) => {
    const userId = request.user!.userId;
    const res = await query("SELECT save_version, payload_json, updated_at FROM saves WHERE user_id=$1", [userId]);
    if (res.rowCount === 0) {
      return reply.send({ saveVersion: 1, payload: {}, updatedAt: null });
    }
    const row = res.rows[0];
    return reply.send({ saveVersion: row.save_version, payload: row.payload_json, updatedAt: row.updated_at });
  });

  app.put("/save", { preHandler: requireAuth }, async (request, reply) => {
    const body = z.object({
      saveVersion: z.number().int().min(1),
      payload: z.record(z.any()),
    }).safeParse(request.body);
    if (!body.success) return reply.code(400).send({ error: "invalid_body", details: body.error.flatten() });
    const userId = request.user!.userId;
    const res = await query(
      `INSERT INTO saves (user_id, save_version, payload_json, updated_at)
       VALUES ($1,$2,$3::jsonb,now())
       ON CONFLICT (user_id) DO UPDATE SET save_version=$2, payload_json=$3::jsonb, updated_at=now()
       RETURNING save_version, updated_at`,
      [userId, body.data.saveVersion, JSON.stringify(body.data.payload)]
    );
    const row = res.rows[0];
    return reply.send({ ok: true, saveVersion: row.save_version, updatedAt: row.updated_at });
  });
}
