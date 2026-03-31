// ============================================
// Core Types for Geospatial Video + Places Platform
// ============================================

export interface Place {
  id: string;
  name: string;
  description: string;
  category: Category;
  tags: string[];
  coverImage: string;
  images: string[];
  location: {
    lat: number;
    lng: number;
    address: string;
    region: string;
  };
  rating: number;
  reviewCount: number;
  views: number;
  saves: number;
  shares: number;
  createdAt: string;
  updatedAt: string;
}

export interface Video {
  id: string;
  title: string;
  description: string;
  thumbnail: string;
  videoUrl: string;
  duration: number; // seconds
  placeId: string;
  placeName: string;
  userId: string;
  userName: string;
  userAvatar: string;
  tags: string[];
  views: number;
  saves: number;
  shares: number;
  likes: number;
  createdAt: string;
}

export interface User {
  id: string;
  name: string;
  avatar: string;
  bio: string;
  followers: number;
  following: number;
  videosCount: number;
}

export interface Review {
  id: string;
  placeId: string;
  userId: string;
  userName: string;
  userAvatar: string;
  rating: number;
  text: string;
  sentimentTags: string[];
  createdAt: string;
  helpful: number;
}

export interface Collection {
  id: string;
  title: string;
  description: string;
  coverImage: string;
  itemCount: number;
  items: (Place | Video)[];
  type: 'editorial' | 'algorithmic';
  curator?: string;
  createdAt: string;
}

export type Category = 'food' | 'stay' | 'shops' | 'hidden-gems';

export interface CategoryInfo {
  id: Category;
  name: string;
  icon: string;
  description: string;
  color: string;
  gradient: string;
  count: number;
}

export type SortOption = 'popular' | 'newest' | 'nearest';

export interface FilterState {
  region: string;
  rating: number;
  distance: number;
  tags: string[];
  sort: SortOption;
  category: Category | null;
}

export interface SearchResult {
  type: 'place' | 'video' | 'tag';
  item: Place | Video | string;
  score: number;
}

export type ViewMode = 'marketplace' | 'map';
