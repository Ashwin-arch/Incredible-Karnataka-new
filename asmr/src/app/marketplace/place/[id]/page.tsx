'use client';

import { use } from 'react';
import { useQuery } from '@tanstack/react-query';
import { motion } from 'framer-motion';
import Image from 'next/image';
import Link from 'next/link';
import VideoCard from '@/components/cards/video-card';
import ReviewList from '@/components/reviews/review-list';
import { fetchPlaceById, fetchReviewsByPlaceId } from '@/lib/api';
import { videos } from '@/lib/mock-data';
import { formatNumber, cn } from '@/lib/utils';
import { useSaveItem, useShare } from '@/hooks';

export default function PlaceDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id: placeId } = use(params);
  const { data: place, isLoading: placeLoading } = useQuery({ queryKey: ['place', placeId], queryFn: () => fetchPlaceById(placeId) });
  const { data: reviews, isLoading: reviewsLoading } = useQuery({ queryKey: ['reviews', placeId], queryFn: () => fetchReviewsByPlaceId(placeId) });
  const { isSaved, toggleSave } = useSaveItem(placeId);
  const { share, copied } = useShare();
  const relatedVideos = videos.filter((v) => v.placeId === placeId);

  if (placeLoading) {
    return (
      <div className="min-h-screen">
        <div className="aspect-[16/9] max-h-[480px] animate-pulse bg-surface" />
        <div className="px-4 py-6 md:px-8 space-y-4">
          <div className="h-8 w-2/3 animate-pulse rounded bg-surface" />
          <div className="h-4 w-1/3 animate-pulse rounded bg-surface" />
          <div className="h-20 w-full animate-pulse rounded bg-surface" />
        </div>
      </div>
    );
  }

  if (!place) {
    return (
      <div className="flex min-h-screen flex-col items-center justify-center text-center">
        <span className="text-5xl">🤷</span>
        <h2 className="mt-4 text-xl font-bold text-heading">Place not found</h2>
        <Link href="/marketplace" className="mt-4 rounded-xl bg-violet-600 px-6 py-2 text-sm font-semibold text-white hover:bg-violet-500 transition-colors">Back to Marketplace</Link>
      </div>
    );
  }

  // Google Maps directions URL
  const mapsDirectionUrl = `https://www.google.com/maps/dir/?api=1&destination=${place.location.lat},${place.location.lng}&destination_place_id=&travelmode=driving`;
  // Google Maps view URL
  const mapsViewUrl = `https://www.google.com/maps/search/?api=1&query=${place.location.lat},${place.location.lng}`;

  return (
    <div className="min-h-screen">
      {/* Hero Image */}
      <div className="relative aspect-[16/9] max-h-[480px] overflow-hidden">
        <Image src={place.coverImage} alt={place.name} fill className="object-cover" sizes="100vw" priority />
        <div className="absolute inset-0 bg-gradient-to-t from-page via-page/20 to-transparent" />
        <div className="absolute left-0 right-0 top-0 flex items-center justify-between p-4 md:p-6">
          <Link href="/marketplace" className="flex h-10 w-10 items-center justify-center rounded-full bg-black/40 text-white backdrop-blur-md transition-colors hover:bg-black/60">
            <svg className="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}><path d="M19 12H5M12 19l-7-7 7-7" /></svg>
          </Link>
          <div className="flex gap-2">
            <button onClick={toggleSave} className={cn('flex h-10 w-10 items-center justify-center rounded-full backdrop-blur-md transition-all', isSaved ? 'bg-violet-500 text-white' : 'bg-black/40 text-white hover:bg-black/60')}>
              <svg className="h-5 w-5" viewBox="0 0 24 24" fill={isSaved ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth={2}><path d="M19 21l-7-5-7 5V5a2 2 0 012-2h10a2 2 0 012 2z" /></svg>
            </button>
            <button onClick={() => share(place.name, window.location.href)} className="flex h-10 w-10 items-center justify-center rounded-full bg-black/40 text-white backdrop-blur-md transition-colors hover:bg-black/60">
              {copied ? '✓' : <svg className="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}><path d="M4 12v8a2 2 0 002 2h12a2 2 0 002-2v-8" /><polyline points="16,6 12,2 8,6" /><line x1="12" y1="2" x2="12" y2="15" /></svg>}
            </button>
          </div>
        </div>
      </div>

      {/* Content */}
      <div className="px-4 py-6 md:px-8 md:py-8">
        <div className="max-w-3xl">
          <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }}>
            <span className="rounded-full bg-violet-500/15 px-3 py-1 text-xs font-semibold text-violet-600 dark:text-violet-400 border border-violet-500/20">
              {place.category.replace('-', ' ')}
            </span>
            <h1 className="mt-4 text-2xl font-bold text-heading md:text-3xl">{place.name}</h1>
            <div className="mt-3 flex flex-wrap items-center gap-4 text-sm text-muted">
              <span className="flex items-center gap-1">📍 {place.location.address}</span>
              <span className="flex items-center gap-1 font-medium text-amber-500">⭐ {place.rating} <span className="text-subtle">({place.reviewCount} reviews)</span></span>
            </div>

            {/* Stats */}
            <div className="mt-4 flex gap-6">
              {[
                { label: 'Views', value: formatNumber(place.views) },
                { label: 'Saves', value: formatNumber(place.saves) },
                { label: 'Shares', value: formatNumber(place.shares) },
              ].map((stat) => (
                <div key={stat.label} className="text-center">
                  <p className="text-lg font-bold text-heading">{stat.value}</p>
                  <p className="text-[10px] font-medium uppercase tracking-wider text-subtle">{stat.label}</p>
                </div>
              ))}
            </div>

            {/* Description */}
            <div className="mt-6 rounded-2xl border border-divider bg-card p-5">
              <h3 className="text-sm font-semibold text-heading mb-2">About</h3>
              <p className="text-sm leading-relaxed text-muted">{place.description}</p>
            </div>

            {/* Tags */}
            <div className="mt-4 flex flex-wrap gap-2">
              {place.tags.map((tag) => (
                <Link key={tag} href={`/marketplace/search?q=${tag}`}
                  className="rounded-full bg-badge-bg px-3 py-1 text-xs font-medium text-muted border border-divider transition-colors hover:bg-surface-hover hover:text-heading">
                  #{tag}
                </Link>
              ))}
            </div>

            {/* Map Actions */}
            <div className="mt-6 flex flex-wrap gap-3">
              <a
                href={mapsDirectionUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="flex items-center gap-2 rounded-xl bg-gradient-to-r from-violet-600 to-fuchsia-600 px-6 py-3 text-sm font-semibold text-white shadow-lg shadow-violet-500/25 transition-all hover:shadow-xl hover:shadow-violet-500/40 hover:scale-[1.02]"
              >
                <svg className="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}>
                  <polygon points="3,11 22,2 13,21 11,13" />
                </svg>
                Get Directions
              </a>
              <a
                href={mapsViewUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="flex items-center gap-2 rounded-xl border border-divider bg-glass px-6 py-3 text-sm font-semibold text-heading transition-all hover:bg-surface-hover hover:scale-[1.02]"
              >
                <svg className="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}>
                  <polygon points="1,6 1,22 8,18 16,22 23,18 23,2 16,6 8,2" />
                  <line x1="8" y1="2" x2="8" y2="18" />
                  <line x1="16" y1="6" x2="16" y2="22" />
                </svg>
                View on Map
              </a>
            </div>
          </motion.div>

          {/* Related Videos */}
          {relatedVideos.length > 0 && (
            <section className="mt-10">
              <h3 className="mb-4 text-lg font-bold text-heading">🎬 Related Videos</h3>
              <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                {relatedVideos.map((video, i) => <VideoCard key={video.id} video={video} index={i} />)}
              </div>
            </section>
          )}

          {/* Reviews */}
          <section className="mt-10">
            {reviewsLoading ? (
              <div className="space-y-4">{[...Array(3)].map((_, i) => <div key={i} className="h-32 animate-pulse rounded-2xl bg-surface" />)}</div>
            ) : (
              <ReviewList reviews={reviews || []} placeId={placeId} />
            )}
          </section>
        </div>
      </div>
    </div>
  );
}
