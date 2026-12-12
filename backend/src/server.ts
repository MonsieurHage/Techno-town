import "dotenv/config";
import Fastify from "fastify";
import cors from "@fastify/cors";
import { registerAuthRoutes } from "./auth.js";
import { registerSaveRoutes } from "./save.js";
import { registerLearningRoutes } from "./learning.js";

const app = Fastify({ logger: true });

await app.register(cors, {
  origin: process.env.CORS_ORIGINS?.split(",") ?? true,
  credentials: true,
});

app.get("/health", async () => ({ ok: true, service: "ville-techno-api" }));
app.get("/", async () => ({ name: "Ville Techno API", version: "0.1.0", docs: "See docs/ARCHITECTURE.md" }));

await registerAuthRoutes(app);
await registerSaveRoutes(app);
await registerLearningRoutes(app);

const port = Number(process.env.PORT ?? 3000);
const host = "0.0.0.0";

try {
  await app.listen({ port, host });
} catch (err) {
  app.log.error(err);
  process.exit(1);
}
