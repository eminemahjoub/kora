import { Router, Response } from 'express';
import { Team } from '../models/Team';
import { Player } from '../models/Player';
import { authMiddleware, AuthRequest } from '../middleware/auth';

const router = Router();

// GET /teams - my teams
router.get('/', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const teams = await Team.find({ ownerId: req.userId })
      .populate('playerIds', 'displayName position age averageRating')
      .lean();
    res.json(teams.map((t) => ({ id: t._id, name: t.name, playerIds: t.playerIds, matches: t.matches })));
  } catch (err) {
    console.error('List teams error:', err);
    res.status(500).json({ error: 'Failed to list teams' });
  }
});

// POST /teams - create team
router.post('/', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const { name, playerIds } = req.body;
    if (!name) {
      res.status(400).json({ error: 'name is required' });
      return;
    }
    const team = await Team.create({
      name: name.trim(),
      ownerId: req.userId,
      playerIds: playerIds ?? [],
    });
    res.status(201).json({ id: team._id, name: team.name, playerIds: team.playerIds, matches: team.matches });
  } catch (err) {
    console.error('Create team error:', err);
    res.status(500).json({ error: 'Failed to create team' });
  }
});

// GET /teams/:id
router.get('/:id', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const team = await Team.findOne({ _id: req.params.id, ownerId: req.userId })
      .populate('playerIds', 'displayName position age averageRating')
      .lean();
    if (!team) {
      res.status(404).json({ error: 'Team not found' });
      return;
    }
    res.json({ id: team._id, name: team.name, playerIds: team.playerIds, matches: team.matches });
  } catch (err) {
    console.error('Get team error:', err);
    res.status(500).json({ error: 'Failed to get team' });
  }
});

// PUT /teams/:id - update (add/remove players, add match)
router.put('/:id', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const team = await Team.findOne({ _id: req.params.id, ownerId: req.userId });
    if (!team) {
      res.status(404).json({ error: 'Team not found' });
      return;
    }
    const { name, playerIds, match } = req.body;
    if (name != null) team.name = name;
    if (Array.isArray(playerIds)) team.playerIds = playerIds;
    if (match && match.date) {
      team.matches.push({
        opponent: match.opponent,
        date: new Date(match.date),
        location: match.location,
        result: match.result,
        playerIds: match.playerIds ?? [],
      });
    }
    await team.save();
    const populated = await Team.findById(team._id).populate('playerIds', 'displayName position age averageRating').lean();
    res.json({ id: populated!._id, name: populated!.name, playerIds: populated!.playerIds, matches: populated!.matches });
  } catch (err) {
    console.error('Update team error:', err);
    res.status(500).json({ error: 'Failed to update team' });
  }
});

// DELETE /teams/:id
router.delete('/:id', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const result = await Team.deleteOne({ _id: req.params.id, ownerId: req.userId });
    if (result.deletedCount === 0) {
      res.status(404).json({ error: 'Team not found' });
      return;
    }
    res.status(204).send();
  } catch (err) {
    console.error('Delete team error:', err);
    res.status(500).json({ error: 'Failed to delete team' });
  }
});

export default router;
