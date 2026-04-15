'use client';
import { use } from 'react';
import { useQuery } from '@tanstack/react-query';
import { motion } from 'framer-motion';
import Image from 'next/image';
import Link from 'next/link';
import PlaceCard from '@/components/cards/place-card';
import { PlaceCardSkeleton } from '@/components/skeletons';
import { fetchCollectionById } from '@/lib/api';
import { Place } from '@/lib/types';

export default function CollectionDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = use(params);
  const { data: collection, isLoading } = useQuery({ queryKey: ['collection', id], queryFn: () => fetchCollectionById(id) });

  if (isLoading) return (<div className="min-h-screen"><div className="aspect-[21/9] animate-pulse bg-surface" /><div className="px-4 py-6 md:px-8 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">{[...Array(6)].map((_, i) => <PlaceCardSkeleton key={i} />)}</div></div>);

  if (!collection) return (<div className="flex min-h-screen flex-col items-center justify-center text-center"><span className="text-5xl">🤷</span><h2 className="mt-4 text-xl font-bold text-heading">Collection not found</h2><Link href="/marketplace" className="mt-4 rounded-xl bg-violet-600 px-6 py-2 text-sm font-semibold text-white hover:bg-violet-500 transition-colors">Back to Marketplace</Link></div>);

  return (
    <div className="min-h-screen">
      <div className="relative aspect-[21/9] max-h-[360px] overflow-hidden">
        <Image src={collection.coverImage} alt={collection.title} fill className="object-cover" sizes="100vw" priority />
        <div className="absolute inset-0 bg-gradient-to-t from-page via-page/40 to-transparent" />
        <div className="absolute bottom-0 left-0 right-0 px-4 pb-8 md:px-8">
          <Link href="/marketplace" className="inline-flex items-center gap-1.5 rounded-full bg-white/10 px-3 py-1 text-xs font-medium text-white/80 backdrop-blur-sm transition-colors hover:bg-white/20 mb-4">← Back</Link>
          <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }}>
            <span className="rounded-full bg-white/15 px-3 py-1 text-xs font-semibold text-white backdrop-blur-md">{collection.type === 'editorial' ? '✨ Curated Collection' : '🔥 Trending Collection'}</span>
            <h1 className="mt-3 text-3xl font-bold text-white md:text-4xl">{collection.title}</h1>
            <p className="mt-2 max-w-lg text-sm text-gray-400">{collection.description}</p>
            <div className="mt-3 flex items-center gap-3 text-sm text-gray-500"><span>{collection.itemCount} places</span>{collection.curator && <><span>·</span><span>Curated by {collection.curator}</span></>}</div>
          </motion.div>
        </div>
      </div>
      <div className="px-4 py-8 md:px-8">
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {collection.items.filter((item): item is Place => 'category' in item).map((place, i) => <PlaceCard key={place.id} place={place} index={i} />)}
        </div>
      </div>
    </div>
  );
}
