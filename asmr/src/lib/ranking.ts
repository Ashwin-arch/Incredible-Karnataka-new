// ============================================
// Ranking Utility
// ============================================

interface RankableItem {
  views: number;
  saves: number;
  shares: number;
  createdAt: string;
}

interface RankingWeights {
  relevance: number;
  recency: number;
  engagement: number;
  proximity: number;
}

const DEFAULT_WEIGHTS: RankingWeights = {
  relevance: 0.35,
  recency: 0.25,
  engagement: 0.30,
  proximity: 0.10,
};

/**
 * Calculate engagement score from views, saves, and shares.
 * Normalized with diminishing returns using log scale.
 */
function engagementScore(item: RankableItem): number {
  const viewScore = Math.log10(item.views + 1) / 6; // max ~6 for 1M views
  const saveScore = Math.log10(item.saves + 1) / 5;
  const shareScore = Math.log10(item.shares + 1) / 4;
  return (viewScore * 0.4 + saveScore * 0.35 + shareScore * 0.25);
}

/**
 * Calculate recency score with exponential time decay.
 * Items from the last 7 days get highest scores.
 */
function recencyScore(createdAt: string): number {
  const now = Date.now();
  const created = new Date(createdAt).getTime();
  const ageInDays = (now - created) / (1000 * 60 * 60 * 24);
  // Half-life of 14 days
  return Math.exp(-0.0495 * ageInDays); // ln(2)/14 ≈ 0.0495
}

/**
 * Calculate proximity score based on distance in km.
 * Returns 1 for nearby, approaching 0 for far away.
 */
function proximityScore(
  itemLat: number,
  itemLng: number,
  userLat: number,
  userLng: number
): number {
  const R = 6371; // Earth radius in km
  const dLat = toRad(itemLat - userLat);
  const dLng = toRad(itemLng - userLng);
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRad(userLat)) * Math.cos(toRad(itemLat)) *
    Math.sin(dLng / 2) * Math.sin(dLng / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  const distance = R * c;
  // Exponential decay with 50km half-distance
  return Math.exp(-0.0139 * distance);
}

function toRad(deg: number): number {
  return deg * (Math.PI / 180);
}

/**
 * Calculate trending score using engagement + time decay.
 * Used for the trending feed.
 */
export function trendingScore(item: RankableItem): number {
  const engagement = engagementScore(item);
  const recency = recencyScore(item.createdAt);
  // Trending = engagement * recency boost
  return engagement * (1 + recency * 2);
}

/**
 * Combined ranking score for search results.
 */
export function rankingScore(
  item: RankableItem & { location?: { lat: number; lng: number } },
  relevanceScore: number = 1,
  userLocation?: { lat: number; lng: number },
  weights: RankingWeights = DEFAULT_WEIGHTS
): number {
  const engagement = engagementScore(item);
  const recency = recencyScore(item.createdAt);
  let proximity = 0.5; // default neutral

  if (userLocation && item.location) {
    proximity = proximityScore(
      item.location.lat,
      item.location.lng,
      userLocation.lat,
      userLocation.lng
    );
  }

  return (
    weights.relevance * relevanceScore +
    weights.recency * recency +
    weights.engagement * engagement +
    weights.proximity * proximity
  );
}

/**
 * Sort items by trending score descending.
 */
export function sortByTrending<T extends RankableItem>(items: T[]): T[] {
  return [...items].sort((a, b) => trendingScore(b) - trendingScore(a));
}

/**
 * Sort items by recency (newest first).
 */
export function sortByNewest<T extends { createdAt: string }>(items: T[]): T[] {
  return [...items].sort(
    (a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
  );
}

/**
 * Sort items by engagement (most popular first).
 */
export function sortByPopular<T extends RankableItem>(items: T[]): T[] {
  return [...items].sort((a, b) => engagementScore(b) - engagementScore(a));
}
