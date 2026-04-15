'use client';

import { motion } from 'framer-motion';
import Image from 'next/image';
import Link from 'next/link';
import { Place } from '@/lib/types';
import { formatNumber } from '@/lib/utils';
import { useSaveItem, useShare } from '@/hooks';
import { cn } from '@/lib/utils';

interface PlaceCardProps {
  place: Place;
  variant?: 'default' | 'compact' | 'featured';
  index?: number;
}

export default function PlaceCard({ place, variant = 'default', index = 0 }: PlaceCardProps) {
  const { isSaved, toggleSave } = useSaveItem(place.id);
  const { share, copied } = useShare();

  const handleShare = (e: React.MouseEvent) => { e.preventDefault(); e.stopPropagation(); share(place.name, `/marketplace/place/${place.id}`); };
  const handleSave = (e: React.MouseEvent) => { e.preventDefault(); e.stopPropagation(); toggleSave(); };

  if (variant === 'featured') {
    return (
      <motion.div initial={{ opacity: 0, scale: 0.95 }} animate={{ opacity: 1, scale: 1 }} transition={{ delay: index * 0.1, duration: 0.5 }}
        className="relative h-[400px] md:h-[480px] w-full shrink-0 overflow-hidden rounded-3xl">
        <Link href={`/marketplace/place/${place.id}`} className="group block h-full">
          <div className="relative h-full w-full overflow-hidden">
            <Image src={place.coverImage} alt={place.name} fill className="object-cover transition-transform duration-700 group-hover:scale-110" sizes="(max-width: 768px) 100vw, 80vw" />
            <div className="absolute inset-0 bg-gradient-to-t from-black/90 via-black/30 to-transparent" />
            <div className="absolute left-4 top-4"><span className="rounded-full bg-white/15 px-3 py-1 text-xs font-semibold text-white backdrop-blur-md">{place.category.replace('-', ' ')}</span></div>
            <div className="absolute right-4 top-4 flex gap-2">
              <button onClick={handleSave} className={cn('flex h-9 w-9 items-center justify-center rounded-full backdrop-blur-md transition-all', isSaved ? 'bg-violet-500 text-white' : 'bg-white/15 text-white hover:bg-white/25')}>
                <svg className="h-4 w-4" viewBox="0 0 24 24" fill={isSaved ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth={2}><path d="M19 21l-7-5-7 5V5a2 2 0 012-2h10a2 2 0 012 2z" /></svg>
              </button>
              <button onClick={handleShare} className="flex h-9 w-9 items-center justify-center rounded-full bg-white/15 text-white backdrop-blur-md transition-all hover:bg-white/25">
                {copied ? '✓' : <svg className="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}><path d="M4 12v8a2 2 0 002 2h12a2 2 0 002-2v-8" /><polyline points="16,6 12,2 8,6" /><line x1="12" y1="2" x2="12" y2="15" /></svg>}
              </button>
            </div>
            <div className="absolute bottom-0 left-0 right-0 p-6">
              <div className="flex items-center gap-2 text-sm text-gray-300">
                <span>📍 {place.location.region}</span><span>·</span><span>⭐ {place.rating}</span><span>·</span><span>{formatNumber(place.views)} views</span>
              </div>
              <h3 className="mt-1.5 text-2xl font-bold text-white md:text-3xl">{place.name}</h3>
              <p className="mt-1 line-clamp-2 text-sm text-gray-400">{place.description}</p>
            </div>
          </div>
        </Link>
      </motion.div>
    );
  }

  if (variant === 'compact') {
    return (
      <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: index * 0.05, duration: 0.4 }}>
        <Link href={`/marketplace/place/${place.id}`} className="group flex gap-3 rounded-2xl border border-divider bg-card p-3 transition-all hover:border-divider-strong hover:bg-card-hover">
          <div className="relative h-20 w-20 shrink-0 overflow-hidden rounded-xl">
            <Image src={place.coverImage} alt={place.name} fill className="object-cover transition-transform duration-500 group-hover:scale-110" sizes="80px" />
          </div>
          <div className="min-w-0 flex-1">
            <h4 className="truncate text-sm font-semibold text-heading">{place.name}</h4>
            <p className="mt-0.5 text-xs text-muted">📍 {place.location.region}</p>
            <div className="mt-1.5 flex items-center gap-2 text-xs text-muted"><span>⭐ {place.rating}</span><span>·</span><span>{formatNumber(place.views)} views</span></div>
          </div>
          <button onClick={handleSave} className="self-start pt-1">
            <svg className={cn('h-4 w-4', isSaved ? 'text-violet-500' : 'text-subtle')} viewBox="0 0 24 24" fill={isSaved ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth={2}><path d="M19 21l-7-5-7 5V5a2 2 0 012-2h10a2 2 0 012 2z" /></svg>
          </button>
        </Link>
      </motion.div>
    );
  }

  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: index * 0.08, duration: 0.5 }}>
      <Link href={`/marketplace/place/${place.id}`}
        className="group block overflow-hidden rounded-2xl border border-divider bg-card transition-all duration-300 hover:border-divider-strong hover:bg-card-hover hover:shadow-xl hover:shadow-violet-500/5">
        <div className="relative aspect-[4/3] overflow-hidden">
          <Image src={place.coverImage} alt={place.name} fill className="object-cover transition-transform duration-700 group-hover:scale-110" sizes="(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 33vw" />
          <div className="absolute inset-0 bg-gradient-to-t from-black/60 to-transparent opacity-0 transition-opacity duration-300 group-hover:opacity-100" />
          <div className="absolute right-3 top-3 flex gap-1.5 opacity-0 transition-opacity duration-300 group-hover:opacity-100">
            <button onClick={handleSave} className={cn('flex h-8 w-8 items-center justify-center rounded-full backdrop-blur-md transition-all', isSaved ? 'bg-violet-500 text-white' : 'bg-black/40 text-white hover:bg-black/60')}>
              <svg className="h-3.5 w-3.5" viewBox="0 0 24 24" fill={isSaved ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth={2}><path d="M19 21l-7-5-7 5V5a2 2 0 012-2h10a2 2 0 012 2z" /></svg>
            </button>
            <button onClick={handleShare} className="flex h-8 w-8 items-center justify-center rounded-full bg-black/40 text-white backdrop-blur-md transition-all hover:bg-black/60">
              <svg className="h-3.5 w-3.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}><path d="M4 12v8a2 2 0 002 2h12a2 2 0 002-2v-8" /><polyline points="16,6 12,2 8,6" /><line x1="12" y1="2" x2="12" y2="15" /></svg>
            </button>
          </div>
          <div className="absolute left-3 top-3">
            <span className="rounded-full bg-black/40 px-2.5 py-1 text-[10px] font-semibold uppercase tracking-wider text-white backdrop-blur-md">{place.category.replace('-', ' ')}</span>
          </div>
        </div>
        <div className="p-4">
          <div className="flex items-start justify-between gap-2">
            <h3 className="text-sm font-semibold text-heading line-clamp-1">{place.name}</h3>
            <span className="flex shrink-0 items-center gap-1 text-xs font-medium text-amber-500">⭐ {place.rating}</span>
          </div>
          <p className="mt-0.5 text-xs text-muted">📍 {place.location.region}</p>
          <p className="mt-2 line-clamp-2 text-xs text-subtle leading-relaxed">{place.description}</p>
          <div className="mt-3 flex items-center gap-3 text-[10px] text-faint">
            <span>{formatNumber(place.views)} views</span>
            <span>{formatNumber(place.saves)} saves</span>
            <span>{place.reviewCount} reviews</span>
          </div>
        </div>
      </Link>
    </motion.div>
  );
}
