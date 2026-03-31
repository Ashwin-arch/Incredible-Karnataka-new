'use client';

import { useState, useRef, useCallback } from 'react';
import { useRouter } from 'next/navigation';
import { motion, AnimatePresence } from 'framer-motion';
import { useSearch, useKeyboardNav } from '@/hooks';
import { Place, Video } from '@/lib/types';
import { cn } from '@/lib/utils';

export default function SearchBar({ sticky = false }: { sticky?: boolean }) {
  const router = useRouter();
  const [isFocused, setIsFocused] = useState(false);
  const inputRef = useRef<HTMLInputElement>(null);
  const { query, search, results, isSearching } = useSearch();

  const handleSelect = useCallback(
    (index: number) => {
      const result = results[index];
      if (!result) return;
      if (result.type === 'place') {
        const place = result.item as Place;
        router.push(`/marketplace/place/${place.id}`);
      } else if (result.type === 'video') {
        const video = result.item as Video;
        router.push(`/marketplace/place/${video.placeId}`);
      } else if (result.type === 'tag') {
        router.push(`/marketplace/search?q=${result.item}`);
      }
      setIsFocused(false);
      search('');
    },
    [results, router, search]
  );

  const { activeIndex, handleKeyDown, resetIndex } = useKeyboardNav(results.length, handleSelect);

  return (
    <div className={cn('relative w-full', sticky && 'sticky top-0 z-40')}>
      <div className={cn(
        'relative transition-all duration-300',
        sticky && 'px-4 py-3 md:px-0 md:py-0',
        sticky && isFocused && 'bg-overlay backdrop-blur-xl'
      )}>
        <div className="relative">
          <div className="pointer-events-none absolute inset-y-0 left-0 flex items-center pl-4">
            <svg className="h-4 w-4 text-muted" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}>
              <circle cx="11" cy="11" r="8" />
              <path d="M21 21l-4.35-4.35" />
            </svg>
          </div>
          <input
            ref={inputRef}
            type="text"
            placeholder="Search places, videos, tags..."
            value={query}
            onChange={(e) => search(e.target.value)}
            onFocus={() => setIsFocused(true)}
            onBlur={() => setTimeout(() => setIsFocused(false), 200)}
            onKeyDown={handleKeyDown}
            className={cn(
              'w-full rounded-2xl border bg-input-bg py-3 pl-11 pr-4 text-sm text-heading',
              'placeholder:text-muted outline-none transition-all duration-300',
              'border-divider focus:border-violet-500/50 focus:bg-input-bg focus:ring-2 focus:ring-violet-500/20'
            )}
          />
          {isSearching && (
            <div className="absolute inset-y-0 right-0 flex items-center pr-4">
              <div className="h-4 w-4 animate-spin rounded-full border-2 border-violet-500 border-t-transparent" />
            </div>
          )}
          {query && !isSearching && (
            <button
              onClick={() => { search(''); resetIndex(); }}
              className="absolute inset-y-0 right-0 flex items-center pr-4 text-muted hover:text-heading"
            >
              <svg className="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}>
                <line x1="18" y1="6" x2="6" y2="18" />
                <line x1="6" y1="6" x2="18" y2="18" />
              </svg>
            </button>
          )}
        </div>
      </div>

      <AnimatePresence>
        {isFocused && results.length > 0 && (
          <motion.div
            initial={{ opacity: 0, y: -8, scale: 0.98 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: -8, scale: 0.98 }}
            transition={{ duration: 0.2 }}
            className="absolute left-0 right-0 top-full z-50 mt-2 overflow-hidden rounded-2xl border border-divider bg-page shadow-2xl backdrop-blur-xl"
          >
            <div className="max-h-[60vh] overflow-y-auto p-2">
              {results.map((result, index) => (
                <button
                  key={`${result.type}-${typeof result.item === 'string' ? result.item : (result.item as Place | Video).id || index}`}
                  onClick={() => handleSelect(index)}
                  className={cn(
                    'flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-left transition-colors',
                    activeIndex === index
                      ? 'bg-violet-500/15 text-heading'
                      : 'text-body hover:bg-surface-hover'
                  )}
                >
                  <span className={cn(
                    'flex h-8 w-8 shrink-0 items-center justify-center rounded-lg text-xs font-bold',
                    result.type === 'place' && 'bg-emerald-500/15 text-emerald-600 dark:text-emerald-400',
                    result.type === 'video' && 'bg-sky-500/15 text-sky-600 dark:text-sky-400',
                    result.type === 'tag' && 'bg-amber-500/15 text-amber-600 dark:text-amber-400'
                  )}>
                    {result.type === 'place' && '📍'}
                    {result.type === 'video' && '🎬'}
                    {result.type === 'tag' && '#'}
                  </span>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-sm font-medium">
                      {result.type === 'tag' ? `#${result.item}` : (result.item as Place | Video).name || (result.item as Video).title}
                    </p>
                    {result.type !== 'tag' && (
                      <p className="truncate text-xs text-muted">
                        {result.type === 'place' ? (result.item as Place).location?.region : (result.item as Video).placeName}
                      </p>
                    )}
                  </div>
                  <span className="text-[10px] text-subtle">{Math.round(result.score * 100)}%</span>
                </button>
              ))}
            </div>
            <div className="border-t border-divider px-4 py-2.5">
              <p className="text-[10px] text-subtle">
                <kbd className="rounded border border-divider px-1 py-0.5 text-muted">↑↓</kbd> Navigate{' '}
                <kbd className="rounded border border-divider px-1 py-0.5 text-muted">↵</kbd> Select{' '}
                <kbd className="rounded border border-divider px-1 py-0.5 text-muted">Esc</kbd> Close
              </p>
            </div>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}
