/**
 * Match players to teams: Age ±2, position match, rating >7.5, location <50km (simplified: no geo for now).
 * Uses plain shapes so Mongoose .lean() results can be passed without casting.
 */
export interface PlayerLike {
  _id: { toString(): string };
  displayName: string;
  position?: string;
  age: number;
  averageRating: number;
}

export interface TeamLike {
  _id: { toString(): string };
  name: string;
  playerIds?: Array<{ age?: number; position?: string; averageRating?: number }>;
}

export function matchPlayers(
  player: PlayerLike,
  teams: TeamLike[],
  options?: { minRating?: number; maxAgeDiff?: number }
): Array<{ teamId: string; teamName: string; score: number; reason: string }> {
  const minRating = options?.minRating ?? 7.5;
  const maxAgeDiff = options?.maxAgeDiff ?? 2;
  const results: Array<{ teamId: string; teamName: string; score: number; reason: string }> = [];

  for (const team of teams) {
    const score = scoreMatch(player, team, { minRating, maxAgeDiff });
    if (score > 0.5) {
      const reason = buildReason(player, team, score);
      results.push({
        teamId: team._id.toString(),
        teamName: team.name,
        score: Math.round(score * 100) / 100,
        reason,
      });
    }
  }

  results.sort((a, b) => b.score - a.score);
  return results.slice(0, 10);
}

function scoreMatch(player: PlayerLike, team: TeamLike, opts: { minRating: number; maxAgeDiff: number }): number {
  let score = 0;
  if (player.averageRating >= opts.minRating) score += 0.4;
  else score += (player.averageRating / 10) * 0.3;

  const roster = team.playerIds ?? [];
  const positionMatch = roster.some((p: { position?: string }) =>
    p.position?.toLowerCase() === player.position?.toLowerCase()
  );
  if (positionMatch) score += 0.3;

  const ageInRange = roster.length === 0 || roster.some((p: { age?: number }) =>
    p.age != null && Math.abs(p.age - player.age) <= opts.maxAgeDiff
  );
  if (ageInRange) score += 0.3;

  return Math.min(1, score);
}

function buildReason(player: PlayerLike, team: TeamLike, score: number): string {
  const parts: string[] = [];
  if (player.averageRating >= 7.5) parts.push('high rating');
  if (player.position) parts.push(`position ${player.position}`);
  parts.push(`match ${(score * 100).toFixed(0)}%`);
  return parts.join(', ');
}

export function getTalentStats(players: PlayerLike[]): {
  total: number;
  avgRating: number;
  byPosition: Record<string, number>;
  topRated: Array<{ id: string; name: string; position: string; rating: number }>;
} {
  const total = players.length;
  const avgRating = total === 0 ? 0 : players.reduce((s, p) => s + p.averageRating, 0) / total;
  const byPosition: Record<string, number> = {};
  for (const p of players) {
    const pos = p.position ?? 'Other';
    byPosition[pos] = (byPosition[pos] ?? 0) + 1;
  }
  const topRated = players
    .slice()
    .sort((a, b) => b.averageRating - a.averageRating)
    .slice(0, 10)
    .map((p) => ({
      id: p._id.toString(),
      name: p.displayName,
      position: p.position ?? '',
      rating: p.averageRating,
    }));
  return { total, avgRating, byPosition, topRated };
}
