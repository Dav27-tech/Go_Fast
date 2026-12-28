import { createServer } from "node:http";
import { app } from "./app";
import { env } from "./config/env";
import { database } from "./config/database";
import { redis } from "./config/redis";

async function startServer(): Promise<void> {
  await database.query("SELECT 1");
  await redis.connect();
  await redis.ping();

  const server = createServer(app);

  server.listen(env.PORT, "0.0.0.0", () => {
    console.info(`GOFAST API listening on port ${env.PORT}`);
  });

  const shutdown = (signal: NodeJS.Signals): void => {
    console.info(`Received ${signal}; shutting down`);
    server.close((error) => {
      if (error) {
        console.error("Failed to close HTTP server:", error);
        process.exitCode = 1;
      }

      void Promise.all([database.end(), redis.quit()])
        .then(() => {
          if (error) {
            console.error("HTTP server shutdown was not clean");
          }
        })
        .catch((shutdownError: unknown) => {
          console.error("Failed to close service connections:", shutdownError);
          process.exitCode = 1;
        });
    });
  };

  process.once("SIGINT", shutdown);
  process.once("SIGTERM", shutdown);
}

void startServer().catch(async (error: unknown) => {
  console.error("Failed to start GOFAST API:", error);
  await Promise.allSettled([database.end(), redis.isOpen ? redis.quit() : Promise.resolve()]);
  process.exitCode = 1;
});
