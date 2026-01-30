import express, { Request, Response } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';

dotenv.config();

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

app.listen(PORT, () => {
  console.log(`STADORA API running at http://localhost:${PORT}`);
});
