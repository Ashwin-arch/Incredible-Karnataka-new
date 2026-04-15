// ============================================
// Custom Hooks
// ============================================

import { useState, useEffect, useCallback, useRef, useMemo } from 'react';
import { useAppStore } from '@/store';
import { searchAll, createPlaceSearchIndex, createVideoSearchIndex } from '@/lib/search';
import { places, videos } from '@/lib/mock-data';
import { allTags } from '@/lib/mock-data';
import { SearchResult } from '@/lib/types';

/**
 * Debounced search hook with Fuse.js
 */
export function useSearch(debounceMs = 300) {
  const { searchQuery, setSearchQuery } = useAppStore();
  const [results, setResults] = useState<SearchResult[]>([]);
  const [isSearching, setIsSearching] = useState(false);
  const timerRef = useRef<NodeJS.Timeout | null>(null);

  const placeIndex = useMemo(() => createPlaceSearchIndex(places), []);
  const videoIndex = useMemo(() => createVideoSearchIndex(videos), []);

  const search = useCallback(
    (query: string) => {
      setSearchQuery(query);

      if (timerRef.current) clearTimeout(timerRef.current);

      if (!query || query.length < 2) {
        setResults([]);
        setIsSearching(false);
        return;
      }

      setIsSearching(true);
      timerRef.current = setTimeout(() => {
        const res = searchAll(query, placeIndex, videoIndex, allTags);
        setResults(res);
        setIsSearching(false);
      }, debounceMs);
    },
    [debounceMs, placeIndex, videoIndex, setSearchQuery]
  );

  useEffect(() => {
    return () => {
      if (timerRef.current) clearTimeout(timerRef.current);
    };
  }, []);

  return { query: searchQuery, search, results, isSearching };
}

/**
 * Infinite scroll hook
 */
export function useInfiniteScroll(
  callback: () => void,
  threshold = 200
) {
  const observerRef = useRef<IntersectionObserver | null>(null);
  const sentinelRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    if (observerRef.current) observerRef.current.disconnect();

    observerRef.current = new IntersectionObserver(
      (entries) => {
        if (entries[0].isIntersecting) {
          callback();
        }
      },
      { rootMargin: `${threshold}px` }
    );

    if (sentinelRef.current) {
      observerRef.current.observe(sentinelRef.current);
    }

    return () => {
      if (observerRef.current) observerRef.current.disconnect();
    };
  }, [callback, threshold]);

  return sentinelRef;
}

/**
 * Save/bookmark toggle hook
 */
export function useSaveItem(itemId: string) {
  const { toggleSave, savedItems } = useAppStore();
  const isSaved = savedItems.has(itemId);
  const toggle = useCallback(() => toggleSave(itemId), [itemId, toggleSave]);
  return { isSaved, toggleSave: toggle };
}

/**
 * Share hook with Web Share API fallback
 */
export function useShare() {
  const [copied, setCopied] = useState(false);

  const share = useCallback(async (title: string, url: string) => {
    if (typeof navigator !== 'undefined' && navigator.share) {
      try {
        await navigator.share({ title, url });
        return;
      } catch {
        // User cancelled
      }
    }
    // Fallback to clipboard
    if (typeof navigator !== 'undefined' && navigator.clipboard) {
      await navigator.clipboard.writeText(url);
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    }
  }, []);

  return { share, copied };
}

/**
 * Keyboard navigation for search results
 */
export function useKeyboardNav(itemCount: number, onSelect: (index: number) => void) {
  const [activeIndex, setActiveIndex] = useState(-1);

  const handleKeyDown = useCallback(
    (e: React.KeyboardEvent) => {
      switch (e.key) {
        case 'ArrowDown':
          e.preventDefault();
          setActiveIndex((prev) => Math.min(prev + 1, itemCount - 1));
          break;
        case 'ArrowUp':
          e.preventDefault();
          setActiveIndex((prev) => Math.max(prev - 1, -1));
          break;
        case 'Enter':
          e.preventDefault();
          if (activeIndex >= 0) onSelect(activeIndex);
          break;
        case 'Escape':
          setActiveIndex(-1);
          break;
      }
    },
    [activeIndex, itemCount, onSelect]
  );

  const resetIndex = useCallback(() => setActiveIndex(-1), []);

  return { activeIndex, handleKeyDown, resetIndex };
}
