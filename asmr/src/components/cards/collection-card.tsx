'use client';
import { motion } from 'framer-motion';
import Image from 'next/image';
import Link from 'next/link';
import { Collection } from '@/lib/types';

export default function CollectionCard({ collection, index = 0 }: { collection: Collection; index?: number }) {
  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: index * 0.1, duration: 0.5 }}>
      <Link href={`/marketplace/collection/${collection.id}`}
        className="group block overflow-hidden rounded-2xl border border-divider bg-card transition-all duration-300 hover:border-divider-strong hover:bg-card-hover hover:shadow-xl hover:shadow-violet-500/5">
        <div className="relative aspect-[16/10] overflow-hidden">
          <Image src={collection.coverImage} alt={collection.title} fill className="object-cover transition-transform duration-700 group-hover:scale-110" sizes="(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 33vw" />
          <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-black/20 to-transparent" />
          <div className="absolute left-3 top-3"><span className="rounded-full bg-white/15 px-2.5 py-0.5 text-[10px] font-semibold text-white backdrop-blur-md">{collection.type === 'editorial' ? '✨ Curated' : '🔥 Trending'}</span></div>
          <div className="absolute bottom-0 left-0 right-0 p-4">
            <h3 className="text-base font-bold text-white">{collection.title}</h3>
            <p className="mt-1 line-clamp-1 text-xs text-gray-300">{collection.description}</p>
            <div className="mt-2 flex items-center gap-2 text-[11px] text-gray-400"><span>{collection.itemCount} places</span>{collection.curator && <><span>·</span><span>by {collection.curator}</span></>}</div>
          </div>
        </div>
      </Link>
    </motion.div>
  );
}
