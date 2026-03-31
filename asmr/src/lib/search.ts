// ============================================
// Search Utility — Fuse.js Integration
// ============================================

import Fuse from 'fuse.js';
import { Place, Video, SearchResult } from './types';

const placeSearchOptions: Fuse.IFuseOptions<Place> = {
  keys: [
    { name: 'name', weight: 0.4 },
    { name: 'description', weight: 0.2 },
    { name: 'tags', weight: 0.25 },
    { name: 'category', weight: 0.1 },
    { name: 'location.region', weight: 0.05 },
  ],
  threshold: 0.4,
  includeScore: true,
  minMatchCharLength: 2,
};

const videoSearchOptions: Fuse.IFuseOptions<Video> = {
  keys: [
    { name: 'title', weight: 0.4 },
    { name: 'description', weight: 0.2 },
    { name: 'tags', weight: 0.25 },
    { name: 'placeName', weight: 0.1 },
    { name: 'userName', weight: 0.05 },
  ],
  threshold: 0.4,
  includeScore: true,
  minMatchCharLength: 2,
};

export function createPlaceSearchIndex(places: Place[]): Fuse<Place> {
  return new Fuse(places, placeSearchOptions);
}

export function createVideoSearchIndex(videos: Video[]): Fuse<Video> {
  return new Fuse(videos, videoSearchOptions);
}

export function searchAll(
  query: string,
  placeIndex: Fuse<Place>,
  videoIndex: Fuse<Video>,
  allTags: string[]
): SearchResult[] {
  if (!query || query.length < 2) return [];

  const placeResults = placeIndex.search(query).map((r) => ({
    type: 'place' as const,
    item: r.item,
    score: 1 - (r.score || 0),
  }));

  const videoResults = videoIndex.search(query).map((r) => ({
    type: 'video' as const,
    item: r.item,
    score: 1 - (r.score || 0),
  }));

  // Fuzzy tag matching
  const tagFuse = new Fuse(allTags, { threshold: 0.3, includeScore: true });
  const tagResults = tagFuse.search(query).slice(0, 5).map((r) => ({
    type: 'tag' as const,
    item: r.item,
    score: 1 - (r.score || 0),
  }));

  const combined: SearchResult[] = [
    ...tagResults,
    ...placeResults,
    ...videoResults,
  ];

  // Sort by score descending
  combined.sort((a, b) => b.score - a.score);

  return combined.slice(0, 20);
}
