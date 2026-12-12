import type { FastifyInstance } from "fastify";
import { z } from "zod";
import { query } from "./db.js";
import { requireAuth } from "./middleware.js";

const EventSchema = z.object({
  eventType: z.string().min(1),
  missionId: z.string().optional(),
  objectiveId: z.string().optional(),
  competencyTag: z.string().optional(),
  level: z.enum(["5e", "4e", "3e"]).optional(),
  success: z.boolean().optional(),
  hintsUsed: z.number().int().min(0).optional(),
  timeSpentSec: z.number().int().min(0).optional(),
  errorTags: z.array(z.string()).optional(),
  metadata: z.record(z.any()).optional(),
});

function nextIntervalDays(current: number, success: boolean, partial: boolean) {
  if (!success && !partial) return 1;
  if (partial) return Math.max(1, Math.round(current * 1.3));
  // success
  if (current <= 1) return 2;
  if (current <= 2) return 5;
  if (current <= 5) return 10;
  if (current <= 10) return 20;
  return Math.min(60, Math.round(current * 2));
}

export async function registerLearningRoutes(app: FastifyInstance) {
  app.post("/learning-events", { preHandler: requireAuth }, async (request, reply) => {
    const body = z.object({ events: z.array(EventSchema).min(1).max(200) }).safeParse(request.body);
    if (!body.success) return reply.code(400).send({ error: "invalid_body", details: body.error.flatten() });
    const userId = request.user!.userId;

    let inserted = 0;
    for (const ev of body.data.events) {
      await query(
        `INSERT INTO learning_events
          (user_id, event_type, mission_id, objective_id, competency_tag, level, success, hints_used, time_spent_sec, error_tags, metadata_json)
         VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10::jsonb,$11::jsonb)`,
        [
          userId,
          ev.eventType,
          ev.missionId ?? null,
          ev.objectiveId ?? (ev.missionId ? `obj_${ev.missionId}` : null),
          ev.competencyTag ?? null,
          ev.level ?? null,
          ev.success ?? null,
          ev.hintsUsed ?? 0,
          ev.timeSpentSec ?? null,
          ev.errorTags ? JSON.stringify(ev.errorTags) : null,
          ev.metadata ? JSON.stringify(ev.metadata) : null,
        ]
      );
      inserted++;

      // Basic spaced repetition upsert when an objective/mission result is reported
      const objectiveId = ev.objectiveId ?? (ev.missionId ? `obj_${ev.missionId}` : null);
      if (objectiveId && (ev.eventType === "mission_result" || ev.eventType === "review_result" || typeof ev.success === "boolean")) {
        const success = ev.success === true;
        const partial = ev.eventType === "mission_result" && ev.success === false && (ev.hintsUsed ?? 0) > 0 ? true : false;
        const lastResult = success ? "success" : partial ? "partial" : "fail";
        const existing = await query(
          "SELECT interval_days, repetitions FROM spaced_reviews WHERE user_id=$1 AND objective_id=$2",
          [userId, objectiveId]
        );
        let intervalDays = 1;
        let repetitions = 0;
        if (existing.rowCount && existing.rowCount > 0) {
          intervalDays = Number(existing.rows[0].interval_days) || 1;
          repetitions = Number(existing.rows[0].repetitions) || 0;
        }
        intervalDays = nextIntervalDays(intervalDays, success, partial);
        repetitions = success ? repetitions + 1 : 0;
        const dueAt = new Date(Date.now() + intervalDays * 24 * 3600 * 1000).toISOString();
        await query(
          `INSERT INTO spaced_reviews (user_id, objective_id, competency_tag, level, due_at, interval_days, repetitions, last_result, updated_at)
           VALUES ($1,$2,$3,$4,$5,$6,$7,$8,now())
           ON CONFLICT (user_id, objective_id) DO UPDATE SET
             competency_tag=COALESCE($3, spaced_reviews.competency_tag),
             level=COALESCE($4, spaced_reviews.level),
             due_at=$5, interval_days=$6, repetitions=$7, last_result=$8, updated_at=now()`,
          [userId, objectiveId, ev.competencyTag ?? null, ev.level ?? null, dueAt, intervalDays, repetitions, lastResult]
        );
      }
    }

    return reply.code(201).send({ ok: true, inserted });
  });

  app.get("/spaced-reviews/due", { preHandler: requireAuth }, async (request, reply) => {
    const userId = request.user!.userId;
    const res = await query(
      `SELECT objective_id, competency_tag, level, due_at, interval_days, repetitions, last_result
       FROM spaced_reviews WHERE user_id=$1 AND due_at <= now() ORDER BY due_at ASC LIMIT 20`,
      [userId]
    );
    return reply.send({ items: res.rows.map(r => ({
      objectiveId: r.objective_id,
      competencyTag: r.competency_tag,
      level: r.level,
      dueAt: r.due_at,
      intervalDays: r.interval_days,
      repetitions: r.repetitions,
      lastResult: r.last_result,
    })) });
  });
}
