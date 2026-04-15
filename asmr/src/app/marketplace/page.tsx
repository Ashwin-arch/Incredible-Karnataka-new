'use client';
import { useQuery } from '@tanstack/react-query';
import { motion } from 'framer-motion';
import Link from 'next/link';
import SearchBar from '@/components/search/search-bar';
import PlaceCard from '@/components/cards/place-card';
import VideoCard from '@/components/cards/video-card';
import CollectionCard from '@/components/cards/collection-card';
import CategoryCard from '@/components/cards/category-card';
import { FeaturedSkeleton, VideoCardSkeleton, CollectionCardSkeleton, CategoryCardSkeleton } from '@/components/skeletons';
import { fetchFeaturedContent, fetchTrendingVideos, fetchCollections, fetchCategories } from '@/lib/api';
import { Place, Video } from '@/lib/types';
import { useAppStore } from '@/store';
import { cn } from '@/lib/utils';

export default function MarketplacePage() {
  const viewMode = useAppStore((s) => s.viewMode);
  const setViewMode = useAppStore((s) => s.setViewMode);
  const { data: featured, isLoading: featuredLoading } = useQuery({ queryKey: ['featured'], queryFn: fetchFeaturedContent });
  const { data: trendingVideos, isLoading: videosLoading } = useQuery({ queryKey: ['trending-videos'], queryFn: fetchTrendingVideos });
  const { data: collections, isLoading: collectionsLoading } = useQuery({ queryKey: ['collections'], queryFn: fetchCollections });
  const { data: categories, isLoading: categoriesLoading } = useQuery({ queryKey: ['categories'], queryFn: fetchCategories });
  const featuredItems = featured as (Place | Video)[] | undefined;

  return (
    <div className="min-h-screen">
      <header className="sticky top-0 z-40 border-b border-divider bg-overlay backdrop-blur-xl">
        <div className="flex items-center gap-4 px-4 py-3 md:px-8">
          <div className="flex items-center gap-2 md:hidden">
            <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-gradient-to-br from-violet-600 to-fuchsia-600 text-sm font-bold text-white">A</div>
          </div>
          <div className="flex-1"><SearchBar /></div>
          <div className="hidden md:flex items-center rounded-xl border border-divider bg-glass p-0.5">
            <button onClick={() => setViewMode('marketplace')} className={cn('rounded-lg px-3 py-1.5 text-xs font-medium transition-all', viewMode === 'marketplace' ? 'bg-violet-600 text-white shadow-lg shadow-violet-500/25' : 'text-muted hover:text-heading')}>Grid</button>
            <button onClick={() => setViewMode('map')} className={cn('rounded-lg px-3 py-1.5 text-xs font-medium transition-all', viewMode === 'map' ? 'bg-violet-600 text-white shadow-lg shadow-violet-500/25' : 'text-muted hover:text-heading')}>Map</button>
          </div>
        </div>
      </header>

      <div className="px-4 py-6 md:px-8 md:py-8 space-y-10 md:space-y-14">
        <section>
          <SectionHeader title="Featured" subtitle="Hand-picked Karnataka experiences just for you" emoji="⭐" />
          {featuredLoading ? <FeaturedSkeleton /> : <FeaturedCarousel items={featuredItems || []} />}
        </section>
        <section>
          <SectionHeader title="Browse Categories" subtitle="Find exactly what you're looking for in Karnataka" emoji="🗂️" />
          {categoriesLoading ? (
            <div className="grid grid-cols-2 gap-3 md:grid-cols-4 md:gap-4">{[...Array(4)].map((_, i) => <CategoryCardSkeleton key={i} />)}</div>
          ) : (
            <div className="grid grid-cols-2 gap-3 md:grid-cols-4 md:gap-4">{categories?.map((cat, i) => <CategoryCard key={cat.id} category={cat} index={i} />)}</div>
          )}
        </section>
        <section>
          <SectionHeader title="Trending Now" subtitle="Most watched Karnataka videos this week" emoji="🔥" linkHref="/marketplace/search?sort=trending" linkLabel="See all" />
          {videosLoading ? (
            <div className="flex gap-4 overflow-hidden">{[...Array(4)].map((_, i) => <VideoCardSkeleton key={i} horizontal />)}</div>
          ) : (
            <div className="flex gap-4 overflow-x-auto pb-4 snap-x snap-mandatory scrollbar-hide -mx-4 px-4 md:-mx-8 md:px-8">{trendingVideos?.map((video, i) => <VideoCard key={video.id} video={video} variant="horizontal" index={i} />)}</div>
          )}
        </section>
        <section>
          <SectionHeader title="Curated Collections" subtitle="Themed journeys crafted by Karnataka locals" emoji="✨" />
          {collectionsLoading ? (
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{[...Array(3)].map((_, i) => <CollectionCardSkeleton key={i} />)}</div>
          ) : (
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{collections?.map((collection, i) => <CollectionCard key={collection.id} collection={collection} index={i} />)}</div>
          )}
        </section>
        <section>
          <SectionHeader title="Recently Added" subtitle="Fresh Karnataka discoveries added this week" emoji="🆕" />
          {featuredLoading ? (
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{[...Array(3)].map((_, i) => <div key={i} className="overflow-hidden rounded-2xl border border-divider bg-card"><div className="aspect-[4/3] animate-pulse bg-surface" /><div className="p-4 space-y-3"><div className="h-4 w-3/4 animate-pulse rounded bg-surface" /><div className="h-3 w-1/2 animate-pulse rounded bg-surface" /></div></div>)}</div>
          ) : (
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{featuredItems?.slice(0, 6).map((item, i) => { if ('category' in item) return <PlaceCard key={item.id} place={item as Place} index={i} />; return null; })}</div>
          )}
        </section>
      </div>
    </div>
  );
}

function FeaturedCarousel({ items }: { items: (Place | Video)[] }) {
  const places = items.filter((i): i is Place => 'category' in i);
  return (
    <div className="relative overflow-hidden rounded-3xl">
      <div className="flex gap-6 overflow-x-auto pb-4 snap-x snap-mandatory scrollbar-hide -mx-4 px-4 md:-mx-8 md:px-8">
        {places.map((place, i) => <div key={place.id} className="w-[85vw] md:w-[60vw] lg:w-[50vw] shrink-0 snap-center"><PlaceCard place={place} variant="featured" index={i} /></div>)}
      </div>
      <div className="mt-4 flex justify-center gap-1.5">{places.map((place, i) => <div key={place.id} className={cn('h-1.5 rounded-full transition-all', i === 0 ? 'w-6 bg-violet-500' : 'w-1.5 bg-faint')} />)}</div>
    </div>
  );
}

function SectionHeader({ title, subtitle, emoji, linkHref, linkLabel }: { title: string; subtitle: string; emoji: string; linkHref?: string; linkLabel?: string }) {
  return (
    <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} className="mb-5 flex items-end justify-between">
      <div>
        <h2 className="flex items-center gap-2 text-xl font-bold text-heading md:text-2xl"><span>{emoji}</span> {title}</h2>
        <p className="mt-0.5 text-sm text-muted">{subtitle}</p>
      </div>
      {linkHref && <Link href={linkHref} className="text-sm font-medium text-violet-600 dark:text-violet-400 hover:text-violet-500 transition-colors">{linkLabel} →</Link>}
    </motion.div>
  );
}
