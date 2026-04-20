import 'dotenv/config';

const toInt = (val, fallback) => {
  const n = Number.parseInt(val, 10);
  return Number.isFinite(n) ? n : fallback;
};

export const env = Object.freeze({
  nodeEnv: process.env.NODE_ENV ?? 'development',
  port: toInt(process.env.PORT, 3000),
  store: (process.env.STORE ?? 'memory').toLowerCase(),
  mongoUri: process.env.MONGODB_URI ?? '',
  openai: {
    apiKey: process.env.OPENAI_API_KEY ?? '',
    model: process.env.OPENAI_MODEL ?? 'gpt-4o-mini',
  },
});

export const isProd = env.nodeEnv === 'production';
