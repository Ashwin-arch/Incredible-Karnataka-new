'use client';

import { useEffect, useState, useMemo } from 'react';
import { MapContainer, TileLayer, Marker, Popup, useMapEvents, GeoJSON } from 'react-leaflet';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { places as allPlaces, videos as allVideos } from '@/lib/mock-data';
import { Place } from '@/lib/types';
import Link from 'next/link';
import { useAppStore } from '@/store';
import Image from 'next/image';
import { formatDuration } from '@/lib/utils';

// Helper to update visible places in the viewport
function MapBoundsTracker({
  places,
  setVisiblePlaces,
}: {
  places: Place[];
  setVisiblePlaces: (places: Place[]) => void;
}) {
  const map = useMapEvents({
    moveend: updateVisible,
    zoomend: updateVisible,
  });

  function updateVisible() {
    const bounds = map.getBounds();
    const visible = places.filter((p) => bounds.contains([p.location.lat, p.location.lng]));
    setVisiblePlaces(visible);
  }

  // Initial trigger
  useEffect(() => {
    updateVisible();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [places]);

  return null;
}

const createIcon = (category: string) => {
  let emoji = '📍';
  if (category === 'food') emoji = '🍛';
  if (category === 'stay') emoji = '🏡';
  if (category === 'shops') emoji = '🛍️';
  if (category === 'hidden-gems') emoji = '💎';

  return L.divIcon({
    html: `<div class="flex h-8 w-8 items-center justify-center rounded-full bg-violet-600 text-[16px] shadow-lg shadow-violet-500/30 ring-2 ring-violet-400/20 transition-transform hover:scale-110">${emoji}</div>`,
    className: 'custom-leaflet-icon bg-transparent border-none',
    iconSize: [32, 32],
    iconAnchor: [16, 32],
    popupAnchor: [0, -32],
  });
};

export default function InteractiveMap({
  setVisiblePlaces,
}: {
  setVisiblePlaces: (places: Place[]) => void;
}) {
  const { isDarkMode, filters, searchQuery } = useAppStore();
  const [geoData, setGeoData] = useState<any>(null);

  useEffect(() => {
    fetch('/karnataka.geojson')
      .then((res) => res.json())
      .then((data) => setGeoData(data))
      .catch((e) => console.error("Could not load karnataka boundary", e));
  }, []);

  // Filter places based on active filters/search
  const filteredPlaces = useMemo(() => {
    let result = [...allPlaces];
    if (filters.region !== 'All Regions') {
      result = result.filter((p) => p.location.region === filters.region);
    }
    if (searchQuery) {
      const q = searchQuery.toLowerCase();
      result = result.filter(
        (p) =>
          p.name.toLowerCase().includes(q) ||
          p.tags.some((t) => t.toLowerCase().includes(q))
      );
    }
    return result;
  }, [filters.region, searchQuery]);

  // Map Tile URLs
  const darkTiles = 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
  const lightTiles = 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png';

  // Center on Karnataka
  const centerPosition: [number, number] = [15.3173, 75.7139]; // Middle of Karnataka

  return (
    <div className="z-10 h-full w-full">
      {/* 
        Tailwind class overrides for Leaflet popups
        Added via global <style> to target Leaflet's dynamically injected classes 
      */}
      <style>{`
        .leaflet-popup-content-wrapper {
          background-color: var(--card);
          color: var(--heading);
          border: 1px solid var(--divider);
          border-radius: 16px;
          padding: 0;
          overflow: hidden;
          box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.5), 0 10px 10px -5px rgba(0, 0, 0, 0.3);
        }
        .leaflet-popup-tip {
          background-color: var(--card);
        }
        .leaflet-popup-content {
          margin: 0;
          width: 280px !important;
        }
        .leaflet-container a.leaflet-popup-close-button {
          color: white;
          padding: 8px 8px 0 0;
          text-shadow: 0 1px 2px rgba(0,0,0,0.8);
          z-index: 50;
        }
      `}</style>

      <MapContainer
        center={centerPosition}
        zoom={7}
        className="h-full w-full"
        zoomControl={false} // Will custom position it if needed, or rely on default
      >
        <TileLayer
          attribution='&copy; <a href="https://carto.com/">CartoDB</a>'
          url={isDarkMode ? darkTiles : lightTiles}
        />

        {geoData && (
          <GeoJSON
            data={geoData}
            style={{
              color: '#8b5cf6', // ui-violet-500
              weight: 2,
              opacity: 0.8,
              fillColor: '#8b5cf6',
              fillOpacity: 0.05,
            }}
          />
        )}

        <MapBoundsTracker places={filteredPlaces} setVisiblePlaces={setVisiblePlaces} />

        {filteredPlaces.map((place) => {
          const placeVideos = allVideos.filter((v) => v.placeId === place.id);

          return (
            <Marker
              key={place.id}
              position={[place.location.lat, place.location.lng]}
              icon={createIcon(place.category)}
            >
              <Popup>
                <div className="flex flex-col">
                  {/* Popup Header / Cover Image */}
                  <div className="relative h-28 w-full overflow-hidden">
                    <img
                      src={place.coverImage}
                      alt={place.name}
                      className="h-full w-full object-cover"
                    />
                    <div className="absolute inset-0 bg-gradient-to-t from-black/80 to-transparent" />
                    <div className="absolute bottom-2 left-3 right-3 flex items-center justify-between">
                      <span className="text-[10px] font-semibold text-white/90">
                        ⭐ {place.rating} ({place.reviewCount})
                      </span>
                      <span className="rounded bg-black/50 px-1.5 py-0.5 text-[9px] font-medium text-white backdrop-blur">
                        {place.category.replace('-', ' ')}
                      </span>
                    </div>
                  </div>

                  {/* Popup Info */}
                  <div className="p-3">
                    <h3 className="text-sm font-bold text-[color:var(--heading)] line-clamp-1">
                      {place.name}
                    </h3>
                    <p className="mt-0.5 text-[10px] text-[color:var(--muted)] line-clamp-2">
                      {place.description}
                    </p>

                    {/* Actions: Directions & Details */}
                    <div className="mt-3 flex gap-2">
                      <a
                        href={`https://www.google.com/maps/dir/?api=1&destination=${place.location.lat},${place.location.lng}`}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="flex flex-1 items-center justify-center gap-1.5 rounded-lg bg-violet-600 px-2 py-1.5 text-[11px] font-semibold text-white transition-colors hover:bg-violet-500"
                      >
                        <svg className="h-3 w-3" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}>
                          <polygon points="3,11 22,2 13,21 11,13" />
                        </svg>
                        Directions
                      </a>
                      <Link
                        href={`/marketplace/place/${place.id}`}
                        className="flex flex-1 items-center justify-center gap-1.5 rounded-lg border border-[color:var(--divider)] bg-[color:var(--glass)] px-2 py-1.5 text-[11px] font-semibold text-[color:var(--heading)] transition-colors hover:bg-[color:var(--surface-hover)]"
                      >
                        Details
                      </Link>
                    </div>

                      {/* Associated Videos preview */}
                    {placeVideos.length > 0 && (
                      <div className="mt-3 border-t border-[color:var(--divider)] pt-2">
                        <p className="mb-1.5 text-[10px] font-bold uppercase tracking-wider text-[color:var(--muted)]">
                          {placeVideos.length} Videos Available
                        </p>
                        <div className="flex gap-2 overflow-hidden">
                          {placeVideos.slice(0, 2).map((video) => (
                            <button
                              key={video.id}
                              onClick={() => {
                                const { setPlayingVideo } = useAppStore.getState();
                                setPlayingVideo(video);
                              }}
                              className="group relative h-12 flex-1 overflow-hidden rounded-md border-0 p-0 cursor-pointer"
                            >
                              <img
                                src={video.thumbnail}
                                alt={video.title}
                                className="h-full w-full object-cover transition-transform group-hover:scale-110"
                              />
                              <div className="absolute inset-0 flex items-center justify-center bg-black/30 opacity-0 transition-opacity group-hover:opacity-100">
                                <span className="text-xs text-white">▶</span>
                              </div>
                            </button>
                          ))}
                        </div>
                      </div>
                    )}
                  </div>
                </div>
              </Popup>
            </Marker>
          );
        })}
      </MapContainer>
    </div>
  );
}
