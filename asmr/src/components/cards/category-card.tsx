'use client';
import { motion } from 'framer-motion';
import Link from 'next/link';
import { CategoryInfo } from '@/lib/types';

export default function CategoryCard({ category, index = 0 }: { category: CategoryInfo; index?: number }) {
  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: index * 0.1, duration: 0.5 }}>
      <Link href={`/marketplace/category/${category.id}`}
        className={`group relative block overflow-hidden rounded-2xl border border-divider bg-gradient-to-br ${category.gradient} p-[1px] transition-all duration-300 hover:scale-[1.02] hover:shadow-xl`}>
        <div className="relative rounded-[15px] bg-page/80 p-5 backdrop-blur-xl transition-all duration-300 group-hover:bg-page/60">
          <div className={`absolute -right-8 -top-8 h-24 w-24 rounded-full bg-gradient-to-br ${category.gradient} opacity-20 blur-2xl transition-opacity duration-500 group-hover:opacity-40`} />
          <span className="relative z-10 text-3xl">{category.icon}</span>
          <h3 className="relative z-10 mt-3 text-base font-bold text-heading">{category.name}</h3>
          <p className="relative z-10 mt-1 text-xs text-muted line-clamp-2">{category.description}</p>
          <p className="relative z-10 mt-3 text-[11px] font-medium text-subtle">{category.count} places</p>
          <div className="absolute bottom-4 right-4 flex h-8 w-8 items-center justify-center rounded-full bg-glass text-muted opacity-0 transition-all duration-300 group-hover:opacity-100 group-hover:translate-x-0.5">
            <svg className="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}><path d="M5 12h14M12 5l7 7-7 7" /></svg>
          </div>
        </div>
      </Link>
    </motion.div>
  );
}
