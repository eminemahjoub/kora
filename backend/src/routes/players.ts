import { Router, Response } from 'express';
import { Player } from '../models/Player';
import { authMiddleware, AuthRequest } from '../middleware/auth';
import { computeOverallRating, computeAverageRating } from '../services/ratingService';

const router = Router();

// GET /players/me - current user's player profile
router.get('/me', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const player = await Player.findOne({ userId: req.userId });
    if (!player) {
      res.status(404).json({ error: 'Player profile not found' });
      return;
    }
    res.json({
      id: player._id,
      userId: player.userId,
      displayName: player.displayName,
      position: player.position,
      age: player.age,
      height: player.height,
      weight: player.weight,
      ratings: player.ratings,
      averageRating: player.averageRating,
      createdAt: player.createdAt,
    });
  } catch (err) {
    console.error('Get player error:', err);
    res.status(500).json({ error: 'Failed to get player' });
  }
});

// PUT /players/me - create or update current user's player profile
router.put('/me', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const { displayName, position, age, height, weight } = req.body;
    if (!displayName || !position || age == null) {
      res.status(400).json({ error: 'displayName, position and age are required' });
      return;
    }
    const player = await Player.findOneAndUpdate(
      { userId: req.userId },
      { displayName, position, age, height, weight },
      { new: true, upsert: true, runValidators: true }
    );
    res.json({
      id: player._id,
      userId: player.userId,
      displayName: player.displayName,
      position: player.position,
      age: player.age,
      height: player.height,
      weight: player.weight,
      averageRating: player.averageRating,
    });
  } catch (err) {
    console.error('Update player error:', err);
    res.status(500).json({ error: 'Failed to update player' });
  }
});

// POST /players/me/ratings - add a post-match rating (AI overall computed)
router.post('/me/ratings', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const { technique, physique, mentality, tactics, matchId } = req.body;
    if (
      technique == null ||
      physique == null ||
      mentality == null ||
      tactics == null
    ) {
      res.status(400).json({ error: 'technique, physique, mentality, tactics are required (0-10)' });
      return;
    }
    const overall = computeOverallRating({ technique, physique, mentality, tactics });
    const player = await Player.findOne({ userId: req.userId });
    if (!player) {
      res.status(404).json({ error: 'Player profile not found. Create profile first.' });
      return;
    }
    const newRating = {
      technique: Number(technique),
      physique: Number(physique),
      mentality: Number(mentality),
      tactics: Number(tactics),
      overall,
      matchId: matchId ?? undefined,
      ratedAt: new Date(),
      ratedBy: req.userId,
    };
    player.ratings.push(newRating);
    player.averageRating = computeAverageRating(player.ratings);
    await player.save();
    res.status(201).json({ rating: newRating, averageRating: player.averageRating });
  } catch (err) {
    console.error('Add rating error:', err);
    res.status(500).json({ error: 'Failed to add rating' });
  }
});

// GET /players - list players (search by name/position)
router.get('/', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const { q, position } = req.query;
    const filter: Record<string, unknown> = {};
    if (typeof q === 'string' && q.trim()) {
      filter.$or = [
        { displayName: new RegExp(q.trim(), 'i') },
        { position: new RegExp(q.trim(), 'i') },
      ];
    }
    if (typeof position === 'string' && position.trim()) {
      filter.position = new RegExp(position.trim(), 'i');
    }
    const players = await Player.find(filter)
      .select('displayName position age averageRating')
      .limit(50)
      .lean();
    res.json(players.map((p) => ({ id: p._id, ...p })));
  } catch (err) {
    console.error('List players error:', err);
    res.status(500).json({ error: 'Failed to list players' });
  }
});

// GET /players/:id - get one player (for profile view)
router.get('/:id', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const player = await Player.findById(req.params.id);
    if (!player) {
      res.status(404).json({ error: 'Player not found' });
      return;
    }
    res.json({
      id: player._id,
      displayName: player.displayName,
      position: player.position,
      age: player.age,
      height: player.height,
      weight: player.weight,
      ratings: player.ratings,
      averageRating: player.averageRating,
    });
  } catch (err) {
    console.error('Get player by id error:', err);
    res.status(500).json({ error: 'Failed to get player' });
  }
});

export default router;
