'use client';
import { use, useMemo } from 'react';
import { useQuery } from '@tanstack/react-query';
import { motion } from 'framer-motion';
import Link from 'next/link';
import PlaceCard from '@/components/cards/place-card';
import FilterPanel from '@/components/filters/filter-panel';
import { PlaceCardSkeleton } from '@/components/skeletons';
import { fetchPlacesByCategory } from '@/lib/api';
import { categories } from '@/lib/mock-data';
import { Category } from '@/lib/types';
import { useAppStore } from '@/store';

export default function CategoryPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = use(params);
  const category = slug as Category;
  const { filters } = useAppStore();
  const categoryInfo = useMemo(() => categories.find((c) => c.id === category), [category]);
  const { data: places, isLoading } = useQuery({ queryKey: ['places-by-category', category, filters], queryFn: () => fetchPlacesByCategory(category, filters) });

  return (
    <div className="min-h-screen">
      <div className={`relative overflow-hidden bg-gradient-to-br ${categoryInfo?.gradient || 'from-violet-600 to-purple-600'}`}>
        <div className="absolute inset-0 bg-black/40" />
        <div className="relative px-4 py-12 md:px-8 md:py-20">
          <Link href="/marketplace" className="inline-flex items-center gap-1.5 rounded-full bg-white/10 px-3 py-1 text-xs font-medium text-white/80 backdrop-blur-sm transition-colors hover:bg-white/20 mb-6">← Back to Marketplace</Link>
          <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.5 }}>
            <span className="text-5xl">{categoryInfo?.icon}</span>
            <h1 className="mt-3 text-3xl font-bold text-white md:text-4xl">{categoryInfo?.name}</h1>
            <p className="mt-2 max-w-md text-sm text-white/70">{categoryInfo?.description}</p>
            <p className="mt-3 text-sm font-medium text-white/50">{categoryInfo?.count} places across Karnataka</p>
          </motion.div>
        </div>
      </div>
      <div className="px-4 py-6 md:px-8">
        <div className="mb-6 flex items-center justify-between"><p className="text-sm text-muted">{places?.length || 0} results</p><FilterPanel /></div>
        {isLoading ? (
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{[...Array(6)].map((_, i) => <PlaceCardSkeleton key={i} />)}</div>
        ) : places && places.length > 0 ? (
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{places.map((place, i) => <PlaceCard key={place.id} place={place} index={i} />)}</div>
        ) : (
          <div className="flex flex-col items-center justify-center rounded-2xl border border-divider bg-card py-16 text-center"><span className="text-4xl">{categoryInfo?.icon}</span><p className="mt-4 text-sm text-muted">No places found in this category</p></div>
        )}
      </div>
    </div>
  );
}
