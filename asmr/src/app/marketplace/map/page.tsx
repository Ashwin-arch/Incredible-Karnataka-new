'use client';
import { useState } from 'react';
import { motion } from 'framer-motion';
import Link from 'next/link';
import dynamic from 'next/dynamic';
import PlaceCard from '@/components/cards/place-card';
import { useAppStore } from '@/store';
import { Place } from '@/lib/types';

// Dynamically import the Leaflet map without SSR since it relies on window/document
const InteractiveMap = dynamic(() => import('@/components/map/map-component'), {
  ssr: false,
  loading: () => (
    <div className="flex h-full w-full items-center justify-center bg-surface text-muted">
      <div className="flex flex-col items-center">
        <div className="mb-4 h-8 w-8 animate-spin rounded-full border-4 border-violet-500 border-t-transparent" />
        <p>Loading Karnataka Map...</p>
      </div>
    </div>
  ),
});

export default function MapPage() {
  const { filters, searchQuery } = useAppStore();
  const [visiblePlaces, setVisiblePlaces] = useState<Place[]>([]);

  return (
    <div className="flex min-h-[calc(100vh-64px)] flex-col md:min-h-screen">
      {/* Map Header / Filter Info (Optional Overlay or Title) */}
      <div className="absolute top-4 left-4 z-40 md:top-6 md:left-6">
        <div className="flex items-center gap-3">
          <Link
            href="/marketplace"
            className="flex h-10 w-10 items-center justify-center rounded-xl border border-divider bg-card/90 text-heading shadow-lg backdrop-blur-md transition-colors hover:bg-surface-hover"
          >
            <svg className="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2}>
              <path strokeLinecap="round" strokeLinejoin="round" d="M15 19l-7-7 7-7" />
            </svg>
          </Link>
          <div className="hidden rounded-xl border border-divider bg-card/90 px-4 py-2 text-sm font-semibold shadow-lg backdrop-blur-md sm:block">
            Karnataka Explorer
          </div>
        </div>
      </div>

      <div className="absolute top-4 right-4 z-40 md:top-6 md:right-6">
        <div className="flex flex-col items-end gap-2">
          {(searchQuery || filters.region !== 'All Regions') && (
            <div className="flex flex-col gap-1.5 md:flex-row md:gap-2 text-right">
              {searchQuery && (
                <span className="rounded-lg bg-violet-500/90 px-3 py-1.5 text-xs font-semibold text-white shadow-lg backdrop-blur-md">
                  Search: &quot;{searchQuery}&quot;
                </span>
              )}
              {filters.region !== 'All Regions' && (
                <span className="rounded-lg bg-emerald-500/90 px-3 py-1.5 text-xs font-semibold text-white shadow-lg backdrop-blur-md">
                  District: {filters.region}
                </span>
              )}
            </div>
          )}
        </div>
      </div>

      {/* The Actual Map */}
      <div className="relative h-[55vh] w-full shrink-0 border-b border-divider md:h-[65vh]">
        <InteractiveMap setVisiblePlaces={setVisiblePlaces} />
      </div>

      {/* Places visible on current map view */}
      <div className="flex-1 bg-page px-4 py-6 md:px-8">
        <div className="mb-4 flex items-center justify-between">
          <h3 className="text-lg font-bold text-heading">
            {visiblePlaces.length > 0
              ? `Places In This Area (${visiblePlaces.length})`
              : 'Zoom or Pan to discover places'}
          </h3>
          <Link
            href="/marketplace"
            className="text-sm font-medium text-violet-600 transition-colors hover:text-violet-500 dark:text-violet-400"
          >
            Grid View →
          </Link>
        </div>

        {visiblePlaces.length > 0 ? (
          <div className="space-y-3 pb-20 md:pb-0">
            {visiblePlaces.slice(0, 10).map((place, i) => (
              <PlaceCard key={place.id} place={place} variant="compact" index={i} />
            ))}
            {visiblePlaces.length > 10 && (
              <p className="mt-4 text-center text-sm font-medium text-muted">
                + {visiblePlaces.length - 10} more in this area. Zoom in to see them!
              </p>
            )}
          </div>
        ) : (
          <div className="flex flex-col items-center justify-center rounded-2xl border border-divider bg-card py-10 text-center md:py-16">
            <span className="text-4xl text-muted">🗺️</span>
            <p className="mt-4 text-sm font-medium text-heading">No places found</p>
            <p className="mt-1 text-xs text-muted">Try panning to another district of Karnataka</p>
          </div>
        )}
      </div>
    </div>
  );
}
