import mongoose from 'mongoose';
import { env } from '../config/env.js';
import { InMemoryTaskRepository } from './task.memory.repository.js';
import { MongoTaskRepository } from './task.mongo.repository.js';

let instance = null;

export const getTaskRepository = () => {
  if (instance) return instance;
  if (env.store === 'mongo') {
    instance = new MongoTaskRepository();
  } else {
    instance = new InMemoryTaskRepository();
  }
  return instance;
};

export const connectStore = async () => {
  if (env.store !== 'mongo') {
    return { driver: 'memory' };
  }
  if (!env.mongoUri) {
    throw new Error('STORE=mongo but MONGODB_URI is not set');
  }
  await mongoose.connect(env.mongoUri);
  return { driver: 'mongo', uri: env.mongoUri };
};

export const disconnectStore = async () => {
  if (env.store === 'mongo' && mongoose.connection.readyState !== 0) {
    await mongoose.disconnect();
  }
};
