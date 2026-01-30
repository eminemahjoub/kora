import { Router, Response } from 'express';
import { Player } from '../models/Player';
import { Team } from '../models/Team';
import { authMiddleware, AuthRequest } from '../middleware/auth';
import { matchPlayers, getTalentStats } from '../services/scoutingService';

const router = Router();

// GET /scouting/talent - list top players (talent list) with stats
router.get('/talent', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const { minRating, limit } = req.query;
    const filter: Record<string, unknown> = {};
    if (typeof minRating === 'string' && minRating !== '') {
      filter.averageRating = { $gte: Number(minRating) };
    }
    const players = await Player.find(filter)
      .sort({ averageRating: -1 })
      .limit(Math.min(Number(limit) || 50, 100))
      .select('displayName position age averageRating ratings')
      .lean();
    const stats = getTalentStats(players as unknown as import('../models/Player').IPlayer[]);
    res.json({
      players: players.map((p) => ({ id: p._id, ...p })),
      stats: {
        total: stats.total,
        avgRating: Math.round(stats.avgRating * 10) / 10,
        byPosition: stats.byPosition,
        topRated: stats.topRated,
      },
    });
  } catch (err) {
    console.error('Talent list error:', err);
    res.status(500).json({ error: 'Failed to get talent list' });
  }
});

// GET /scouting/match/:playerId - get team matches for a player (AI matching)
router.get('/match/:playerId', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const player = await Player.findById(req.params.playerId).lean();
    if (!player) {
      res.status(404).json({ error: 'Player not found' });
      return;
    }
    const teams = await Team.find({ ownerId: req.userId })
      .populate('playerIds', 'age position averageRating')
      .lean();
    const matches = matchPlayers(
      player as unknown as import('../models/Player').IPlayer,
      teams as unknown as import('../services/scoutingService').Parameters<typeof matchPlayers>[1],
      { minRating: 7.5, maxAgeDiff: 2 }
    );
    res.json({ playerId: req.params.playerId, matches });
  } catch (err) {
    console.error('Match player error:', err);
    res.status(500).json({ error: 'Failed to match player' });
  }
});

// GET /scouting/analytics - dashboard stats
router.get('/analytics', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const players = await Player.find().select('displayName position age averageRating').lean();
    const stats = getTalentStats(players as unknown as import('../models/Player').IPlayer[]);
    res.json({
      totalPlayers: stats.total,
      avgRating: Math.round(stats.avgRating * 10) / 10,
      byPosition: stats.byPosition,
      topRated: stats.topRated,
    });
  } catch (err) {
    console.error('Analytics error:', err);
    res.status(500).json({ error: 'Failed to get analytics' });
  }
});

export default router;
