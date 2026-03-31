// ============================================
// Global Store — Zustand
// ============================================

import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { FilterState, ViewMode, Category } from '@/lib/types';

interface AppState {
  // View mode
  viewMode: ViewMode;
  setViewMode: (mode: ViewMode) => void;

  // Search
  searchQuery: string;
  setSearchQuery: (query: string) => void;

  // Filters
  filters: FilterState;
  setFilters: (filters: Partial<FilterState>) => void;
  resetFilters: () => void;

  // Selected place
  selectedPlaceId: string | null;
  setSelectedPlaceId: (id: string | null) => void;

  // Saved items (bookmarks)
  savedItems: Set<string>;
  toggleSave: (id: string) => void;
  isSaved: (id: string) => boolean;

  // Dark mode
  isDarkMode: boolean;
  toggleDarkMode: () => void;

  // Mobile nav
  isMobileNavOpen: boolean;
  setMobileNavOpen: (open: boolean) => void;

  // Global Video Player
  playingVideo: any | null;
  setPlayingVideo: (video: any | null) => void;
}

const defaultFilters: FilterState = {
  region: 'All Regions',
  rating: 0,
  distance: 100,
  tags: [],
  sort: 'popular',
  category: null,
};

export const useAppStore = create<AppState>()(
  persist(
    (set, get) => ({
      // View mode
      viewMode: 'marketplace',
      setViewMode: (mode) => set({ viewMode: mode }),

      // Search
      searchQuery: '',
      setSearchQuery: (query) => set({ searchQuery: query }),

      // Filters
      filters: { ...defaultFilters },
      setFilters: (newFilters) =>
        set((state) => ({
          filters: { ...state.filters, ...newFilters },
        })),
      resetFilters: () => set({ filters: { ...defaultFilters } }),

      // Selected place
      selectedPlaceId: null,
      setSelectedPlaceId: (id) => set({ selectedPlaceId: id }),

      // Saved items
      savedItems: new Set<string>(),
      toggleSave: (id) =>
        set((state) => {
          const newSaved = new Set(state.savedItems);
          if (newSaved.has(id)) {
            newSaved.delete(id);
          } else {
            newSaved.add(id);
          }
          return { savedItems: newSaved };
        }),
      isSaved: (id) => get().savedItems.has(id),

      // Dark mode
      isDarkMode: true,
      toggleDarkMode: () =>
        set((state) => ({ isDarkMode: !state.isDarkMode })),

      // Mobile nav
      isMobileNavOpen: false,
      setMobileNavOpen: (open) => set({ isMobileNavOpen: open }),

      // Global Video Player
      playingVideo: null,
      setPlayingVideo: (video) => set({ playingVideo: video }),
    }),
    {
      name: 'asmr-marketplace',
      partialize: (state) => ({
        savedItems: Array.from(state.savedItems),
        isDarkMode: state.isDarkMode,
        filters: state.filters,
        searchQuery: state.searchQuery,
      }),
      merge: (persisted: unknown, current) => {
        const typed = persisted as Record<string, unknown> | null;
        return {
          ...current,
          ...(typed || {}),
          savedItems: new Set(
            (typed?.savedItems as string[] | undefined) || []
          ),
        };
      },
    }
  )
);
