import { createApp } from './app.js';
import { env } from './config/env.js';
import { connectStore, disconnectStore } from './repositories/task.repository.js';

const bootstrap = async () => {
  const store = await connectStore();
  const app = createApp();

  const server = app.listen(env.port, () => {
    console.log(
      `[api] listening on http://localhost:${env.port} (store=${store.driver}, env=${env.nodeEnv})`,
    );
  });

  const shutdown = async (signal) => {
    console.log(`[api] ${signal} received — shutting down`);
    server.close(async () => {
      await disconnectStore();
      process.exit(0);
    });
    setTimeout(() => process.exit(1), 10_000).unref();
  };

  ['SIGINT', 'SIGTERM'].forEach((sig) => process.on(sig, () => shutdown(sig)));
};

bootstrap().catch((err) => {
  console.error('[api] failed to start', err);
  process.exit(1);
});
