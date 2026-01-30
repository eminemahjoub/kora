import { IRating } from '../models/Player';

/**
 * Simple AI-style rating: weighted average of Technique, Physique, Mentality, Tactics.
 */
export function computeOverallRating(r: { technique: number; physique: number; mentality: number; tactics: number }): number {
  const weights = { technique: 0.3, physique: 0.25, mentality: 0.25, tactics: 0.2 };
  const overall =
    r.technique * weights.technique +
    r.physique * weights.physique +
    r.mentality * weights.mentality +
    r.tactics * weights.tactics;
  return Math.round(overall * 10) / 10;
}

export function computeAverageRating(ratings: IRating[]): number {
  if (ratings.length === 0) return 0;
  const sum = ratings.reduce((acc, r) => acc + r.overall, 0);
  return Math.round((sum / ratings.length) * 10) / 10;
}
