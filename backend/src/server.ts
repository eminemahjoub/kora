import path from 'path';
import express, { Request, Response } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import { connectDb } from './config/db';
import authRoutes from './routes/auth';
import usersRoutes from './routes/users';
import playersRoutes from './routes/players';
import teamsRoutes from './routes/teams';
import fieldsRoutes from './routes/fields';
import scoutingRoutes from './routes/scouting';

dotenv.config({ path: path.resolve(__dirname, '../.env') });

const app = express();
const PORT = process.env.PORT ?? 4000;

app.use(cors());
app.use(express.json());

app.get('/health', (_req: Request, res: Response) => {
  res.json({ status: 'ok', service: 'STADORA API', version: '1.0.0' });
});

app.get('/', (_req: Request, res: Response) => {
  res.json({
    message: 'STADORA - Professional Football Platform',
    docs: '/health',
  });
});

app.use('/auth', authRoutes);
app.use('/users', usersRoutes);
app.use('/players', playersRoutes);
app.use('/teams', teamsRoutes);
app.use('/fields', fieldsRoutes);
app.use('/scouting', scoutingRoutes);

async function start(): Promise<void> {
  await connectDb();
  app.listen(PORT, () => {
    console.log(`STADORA API running at http://localhost:${PORT}`);
  });
}

start().catch((err) => {
  console.error(err);
  process.exit(1);
});
