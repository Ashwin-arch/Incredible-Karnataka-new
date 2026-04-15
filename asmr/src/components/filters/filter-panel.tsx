'use client';
import { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { useAppStore } from '@/store';
import { regions } from '@/lib/mock-data';
import { SortOption } from '@/lib/types';
import { cn } from '@/lib/utils';

const sortOptions: { value: SortOption; label: string; icon: string }[] = [
  { value: 'popular', label: 'Popular', icon: '🔥' },
  { value: 'newest', label: 'Newest', icon: '✨' },
  { value: 'nearest', label: 'Nearest', icon: '📍' },
];
const ratingOptions = [0, 3, 3.5, 4, 4.5];

export default function FilterPanel() {
  const [isOpen, setIsOpen] = useState(false);
  const { filters, setFilters, resetFilters } = useAppStore();
  const activeFiltersCount = [filters.region !== 'All Regions', filters.rating > 0, filters.tags.length > 0].filter(Boolean).length;

  return (
    <div className="relative">
      <button onClick={() => setIsOpen(!isOpen)} className={cn(
        'flex items-center gap-2 rounded-xl border px-4 py-2 text-sm font-medium transition-all',
        isOpen || activeFiltersCount > 0 ? 'border-violet-500/30 bg-violet-500/10 text-violet-600 dark:text-violet-400' : 'border-divider bg-glass text-muted hover:bg-surface-hover hover:text-heading'
      )}>
        <svg className="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}><line x1="4" y1="6" x2="20" y2="6" /><line x1="8" y1="12" x2="16" y2="12" /><line x1="11" y1="18" x2="13" y2="18" /></svg>
        Filters
        {activeFiltersCount > 0 && <span className="flex h-5 w-5 items-center justify-center rounded-full bg-violet-500 text-[10px] font-bold text-white">{activeFiltersCount}</span>}
      </button>

      <AnimatePresence>
        {isOpen && (
          <motion.div initial={{ opacity: 0, y: -8, scale: 0.98 }} animate={{ opacity: 1, y: 0, scale: 1 }} exit={{ opacity: 0, y: -8, scale: 0.98 }} transition={{ duration: 0.2 }}
            className="absolute right-0 top-full z-40 mt-2 w-80 overflow-hidden rounded-2xl border border-divider bg-page p-5 shadow-2xl backdrop-blur-xl">
            <div className="mb-5">
              <h4 className="mb-2.5 text-xs font-semibold uppercase tracking-wider text-muted">Sort By</h4>
              <div className="flex gap-2">{sortOptions.map((opt) => (
                <button key={opt.value} onClick={() => setFilters({ sort: opt.value })} className={cn('flex items-center gap-1.5 rounded-lg border px-3 py-1.5 text-xs font-medium transition-all',
                  filters.sort === opt.value ? 'border-violet-500/30 bg-violet-500/10 text-violet-600 dark:text-violet-400' : 'border-divider bg-glass text-muted hover:bg-surface-hover'
                )}><span>{opt.icon}</span> {opt.label}</button>
              ))}</div>
            </div>
            <div className="mb-5">
              <h4 className="mb-2.5 text-xs font-semibold uppercase tracking-wider text-muted">District</h4>
              <select value={filters.region} onChange={(e) => setFilters({ region: e.target.value })} className="w-full rounded-lg border border-divider bg-input-bg px-3 py-2 text-sm text-heading outline-none focus:border-violet-500/50 focus:ring-1 focus:ring-violet-500/20">
                {regions.map((r) => <option key={r} value={r} className="bg-page">{r}</option>)}
              </select>
            </div>
            <div className="mb-5">
              <h4 className="mb-2.5 text-xs font-semibold uppercase tracking-wider text-muted">Minimum Rating</h4>
              <div className="flex gap-2">{ratingOptions.map((r) => (
                <button key={r} onClick={() => setFilters({ rating: r })} className={cn('rounded-lg border px-3 py-1.5 text-xs font-medium transition-all',
                  filters.rating === r ? 'border-amber-500/30 bg-amber-500/10 text-amber-600 dark:text-amber-400' : 'border-divider bg-glass text-muted hover:bg-surface-hover'
                )}>{r === 0 ? 'Any' : `⭐ ${r}+`}</button>
              ))}</div>
            </div>
            <div className="flex justify-between pt-2 border-t border-divider">
              <button onClick={() => { resetFilters(); setIsOpen(false); }} className="text-xs font-medium text-muted hover:text-heading transition-colors">Reset All</button>
              <button onClick={() => setIsOpen(false)} className="rounded-lg bg-violet-600 px-4 py-1.5 text-xs font-semibold text-white transition-colors hover:bg-violet-500">Apply</button>
            </div>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}
