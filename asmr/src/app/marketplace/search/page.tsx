'use client';
import { useState, useMemo } from 'react';
import { motion } from 'framer-motion';
import SearchBar from '@/components/search/search-bar';
import PlaceCard from '@/components/cards/place-card';
import VideoCard from '@/components/cards/video-card';
import FilterPanel from '@/components/filters/filter-panel';
import { places, videos } from '@/lib/mock-data';
import { useAppStore } from '@/store';
import { sortByTrending, sortByNewest, sortByPopular } from '@/lib/ranking';
import { cn } from '@/lib/utils';

type TabType = 'all' | 'places' | 'videos';

export default function SearchPage() {
  const [activeTab, setActiveTab] = useState<TabType>('all');
  const { filters } = useAppStore();

  const filteredPlaces = useMemo(() => {
    let filtered = [...places];
    if (filters.region && filters.region !== 'All Regions') filtered = filtered.filter((p) => p.location.region === filters.region);
    if (filters.rating > 0) filtered = filtered.filter((p) => p.rating >= filters.rating);
    switch (filters.sort) { case 'newest': return sortByNewest(filtered); case 'popular': return sortByPopular(filtered); default: return sortByPopular(filtered); }
  }, [filters]);

  const sortedVideos = useMemo(() => {
    switch (filters.sort) { case 'newest': return sortByNewest([...videos]); case 'popular': return sortByPopular([...videos]); default: return sortByTrending([...videos]); }
  }, [filters.sort]);

  const tabs: { value: TabType; label: string; count: number }[] = [
    { value: 'all', label: 'All', count: filteredPlaces.length + sortedVideos.length },
    { value: 'places', label: 'Places', count: filteredPlaces.length },
    { value: 'videos', label: 'Videos', count: sortedVideos.length },
  ];

  return (
    <div className="min-h-screen">
      <header className="sticky top-0 z-40 border-b border-divider bg-overlay backdrop-blur-xl"><div className="px-4 py-3 md:px-8"><SearchBar /></div></header>
      <div className="px-4 py-6 md:px-8">
        <div className="mb-6 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex gap-1 rounded-xl border border-divider bg-glass p-1">
            {tabs.map((tab) => (
              <button key={tab.value} onClick={() => setActiveTab(tab.value)} className={cn('relative rounded-lg px-4 py-1.5 text-sm font-medium transition-all', activeTab === tab.value ? 'text-white' : 'text-muted hover:text-heading')}>
                {activeTab === tab.value && <motion.div layoutId="searchTab" className="absolute inset-0 rounded-lg bg-violet-600 shadow-lg shadow-violet-500/25" transition={{ type: 'spring', stiffness: 400, damping: 30 }} />}
                <span className="relative z-10">{tab.label}<span className="ml-1.5 text-xs opacity-70">{tab.count}</span></span>
              </button>
            ))}
          </div>
          <FilterPanel />
        </div>
        {(activeTab === 'all' || activeTab === 'places') && (
          <section className="mb-10">
            {activeTab === 'all' && <h3 className="mb-4 text-lg font-bold text-heading">📍 Places</h3>}
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{filteredPlaces.map((place, i) => <PlaceCard key={place.id} place={place} index={i} />)}</div>
            {filteredPlaces.length === 0 && <div className="flex flex-col items-center justify-center rounded-2xl border border-divider bg-card py-16 text-center"><span className="text-4xl">🔍</span><p className="mt-4 text-sm text-muted">No places match your filters</p></div>}
          </section>
        )}
        {(activeTab === 'all' || activeTab === 'videos') && (
          <section>
            {activeTab === 'all' && <h3 className="mb-4 text-lg font-bold text-heading">🎬 Videos</h3>}
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{sortedVideos.map((video, i) => <VideoCard key={video.id} video={video} index={i} />)}</div>
          </section>
        )}
      </div>
    </div>
  );
}
