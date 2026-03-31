'use client';
import { useMemo } from 'react';
import { motion } from 'framer-motion';
import Link from 'next/link';
import PlaceCard from '@/components/cards/place-card';
import VideoCard from '@/components/cards/video-card';
import { useAppStore } from '@/store';
import { places, videos } from '@/lib/mock-data';

export default function SavedPage() {
  const { savedItems } = useAppStore();
  const savedPlaces = useMemo(() => places.filter((p) => savedItems.has(p.id)), [savedItems]);
  const savedVideos = useMemo(() => videos.filter((v) => savedItems.has(v.id)), [savedItems]);
  const isEmpty = savedPlaces.length === 0 && savedVideos.length === 0;

  return (
    <div className="min-h-screen px-4 py-6 md:px-8 md:py-8">
      <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
        <h1 className="text-2xl font-bold text-heading md:text-3xl">💾 Saved Items</h1>
        <p className="mt-1 text-sm text-muted">{savedItems.size} items saved</p>
      </motion.div>
      {isEmpty ? (
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} className="mt-16 flex flex-col items-center justify-center text-center">
          <span className="text-6xl">📌</span>
          <h2 className="mt-6 text-lg font-bold text-heading">Nothing saved yet</h2>
          <p className="mt-2 max-w-sm text-sm text-muted">Start exploring Karnataka and save places you love.</p>
          <Link href="/marketplace" className="mt-6 rounded-xl bg-violet-600 px-6 py-2.5 text-sm font-semibold text-white transition-colors hover:bg-violet-500">Explore Karnataka</Link>
        </motion.div>
      ) : (
        <div className="mt-8 space-y-10">
          {savedPlaces.length > 0 && <section><h3 className="mb-4 text-lg font-bold text-heading">📍 Places</h3><div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{savedPlaces.map((place, i) => <PlaceCard key={place.id} place={place} index={i} />)}</div></section>}
          {savedVideos.length > 0 && <section><h3 className="mb-4 text-lg font-bold text-heading">🎬 Videos</h3><div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{savedVideos.map((video, i) => <VideoCard key={video.id} video={video} index={i} />)}</div></section>}
        </div>
      )}
    </div>
  );
}
