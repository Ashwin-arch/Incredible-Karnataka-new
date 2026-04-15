// ============================================
// Mock API Layer
// ============================================

import { places, videos, collections, reviews, categories, regions } from './mock-data';
import { Place, Video, Collection, Review, Category, FilterState } from './types';
import { sortByTrending, sortByNewest, sortByPopular } from './ranking';

// Simulate network latency
const delay = (ms: number) => new Promise((r) => setTimeout(r, ms));

export async function fetchFeaturedContent(): Promise<(Place | Video)[]> {
  await delay(600);
  return [places[3], places[1], places[0], places[9], places[4]];
}

export async function fetchTrendingVideos(): Promise<Video[]> {
  await delay(400);
  return sortByTrending(videos);
}

export async function fetchCollections(): Promise<Collection[]> {
  await delay(500);
  return collections;
}

export async function fetchCollectionById(id: string): Promise<Collection | undefined> {
  await delay(300);
  return collections.find((c) => c.id === id);
}

export async function fetchCategories() {
  await delay(200);
  return categories;
}

export async function fetchPlacesByCategory(
  category: Category,
  filters?: Partial<FilterState>
): Promise<Place[]> {
  await delay(500);
  let filtered = places.filter((p) => p.category === category);

  if (filters?.region && filters.region !== 'All Regions') {
    filtered = filtered.filter((p) => p.location.region === filters.region);
  }

  if (filters?.rating && filters.rating > 0) {
    filtered = filtered.filter((p) => p.rating >= filters.rating);
  }

  if (filters?.tags && filters.tags.length > 0) {
    filtered = filtered.filter((p) =>
      filters.tags!.some((tag) => p.tags.includes(tag))
    );
  }

  switch (filters?.sort) {
    case 'newest':
      return sortByNewest(filtered);
    case 'popular':
      return sortByPopular(filtered);
    case 'nearest':
    default:
      return sortByPopular(filtered); // fallback without real location
  }
}

export async function fetchPlaceById(id: string): Promise<Place | undefined> {
  await delay(300);
  return places.find((p) => p.id === id);
}

export async function fetchVideoById(id: string): Promise<Video | undefined> {
  await delay(300);
  return videos.find((v) => v.id === id);
}

export async function fetchReviewsByPlaceId(placeId: string): Promise<Review[]> {
  await delay(400);
  return reviews.filter((r) => r.placeId === placeId);
}

export async function fetchPlaces(page: number = 1, limit: number = 6): Promise<{
  data: Place[];
  hasMore: boolean;
  total: number;
}> {
  await delay(400);
  const start = (page - 1) * limit;
  const data = places.slice(start, start + limit);
  return {
    data,
    hasMore: start + limit < places.length,
    total: places.length,
  };
}

export async function fetchVideos(page: number = 1, limit: number = 6): Promise<{
  data: Video[];
  hasMore: boolean;
  total: number;
}> {
  await delay(400);
  const start = (page - 1) * limit;
  const sorted = sortByTrending(videos);
  const data = sorted.slice(start, start + limit);
  return {
    data,
    hasMore: start + limit < sorted.length,
    total: sorted.length,
  };
}

export async function fetchRegions(): Promise<string[]> {
  await delay(100);
  return regions;
}

export { places, videos, categories, reviews, collections };
