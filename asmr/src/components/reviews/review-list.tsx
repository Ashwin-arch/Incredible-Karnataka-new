'use client';

import { useState } from 'react';
import { motion } from 'framer-motion';
import Image from 'next/image';
import { Review } from '@/lib/types';
import { timeAgo, cn } from '@/lib/utils';

interface ReviewListProps {
  reviews: Review[];
  placeId: string;
}

export default function ReviewList({ reviews, placeId }: ReviewListProps) {
  const [showForm, setShowForm] = useState(false);

  const avgRating = reviews.length
    ? (reviews.reduce((s, r) => s + r.rating, 0) / reviews.length).toFixed(1)
    : '0';

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h3 className="text-lg font-bold text-white">Reviews</h3>
          <p className="mt-0.5 text-sm text-gray-500">
            {reviews.length} reviews · Average ⭐ {avgRating}
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="rounded-xl bg-violet-600 px-4 py-2 text-sm font-semibold text-white transition-colors hover:bg-violet-500"
        >
          Write Review
        </button>
      </div>

      {/* Add Review Form */}
      {showForm && (
        <ReviewForm
          placeId={placeId}
          onClose={() => setShowForm(false)}
        />
      )}

      {/* Review Cards */}
      <div className="space-y-4">
        {reviews.map((review, i) => (
          <ReviewCard key={review.id} review={review} index={i} />
        ))}
      </div>
    </div>
  );
}

function ReviewCard({ review, index }: { review: Review; index: number }) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 10 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ delay: index * 0.08 }}
      className="rounded-2xl border border-white/5 bg-white/[0.02] p-4"
    >
      <div className="flex items-start gap-3">
        <Image
          src={review.userAvatar}
          alt={review.userName}
          width={36}
          height={36}
          className="rounded-full ring-2 ring-white/10"
        />
        <div className="min-w-0 flex-1">
          <div className="flex items-center justify-between">
            <h4 className="text-sm font-semibold text-white">{review.userName}</h4>
            <span className="text-[11px] text-gray-600">{timeAgo(review.createdAt)}</span>
          </div>

          {/* Stars */}
          <div className="mt-1 flex items-center gap-0.5">
            {[1, 2, 3, 4, 5].map((star) => (
              <svg
                key={star}
                className={cn(
                  'h-3.5 w-3.5',
                  star <= review.rating ? 'text-amber-400' : 'text-gray-700'
                )}
                viewBox="0 0 24 24"
                fill="currentColor"
              >
                <polygon points="12,2 15.09,8.26 22,9.27 17,14.14 18.18,21.02 12,17.77 5.82,21.02 7,14.14 2,9.27 8.91,8.26" />
              </svg>
            ))}
          </div>

          {/* Text */}
          <p className="mt-2 text-sm text-gray-300 leading-relaxed">{review.text}</p>

          {/* Sentiment Tags */}
          {review.sentimentTags.length > 0 && (
            <div className="mt-3 flex flex-wrap gap-1.5">
              {review.sentimentTags.map((tag) => (
                <span
                  key={tag}
                  className="rounded-full bg-white/5 px-2.5 py-0.5 text-[10px] font-medium text-gray-400 border border-white/5"
                >
                  {tag}
                </span>
              ))}
            </div>
          )}

          {/* Helpful */}
          <div className="mt-3 flex items-center gap-2">
            <button className="flex items-center gap-1 text-[11px] text-gray-600 hover:text-gray-400 transition-colors">
              <svg className="h-3 w-3" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}>
                <path d="M14 9V5a3 3 0 00-3-3l-4 9v11h11.28a2 2 0 002-1.7l1.38-9a2 2 0 00-2-2.3H14z" />
                <path d="M7 22H4a2 2 0 01-2-2v-7a2 2 0 012-2h3" />
              </svg>
              Helpful ({review.helpful})
            </button>
          </div>
        </div>
      </div>
    </motion.div>
  );
}

function ReviewForm({ placeId, onClose }: { placeId: string; onClose: () => void }) {
  const [rating, setRating] = useState(0);
  const [hoveredStar, setHoveredStar] = useState(0);
  const [text, setText] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    // In production, this would POST to an API
    alert(`Review submitted: ${rating} stars - "${text}" for place ${placeId}`);
    onClose();
  };

  return (
    <motion.form
      initial={{ opacity: 0, height: 0 }}
      animate={{ opacity: 1, height: 'auto' }}
      exit={{ opacity: 0, height: 0 }}
      onSubmit={handleSubmit}
      className="rounded-2xl border border-violet-500/20 bg-violet-500/5 p-5 space-y-4"
    >
      {/* Star Rating */}
      <div>
        <label className="block text-xs font-semibold uppercase tracking-wider text-gray-500 mb-2">
          Your Rating
        </label>
        <div className="flex gap-1">
          {[1, 2, 3, 4, 5].map((star) => (
            <button
              key={star}
              type="button"
              onMouseEnter={() => setHoveredStar(star)}
              onMouseLeave={() => setHoveredStar(0)}
              onClick={() => setRating(star)}
              className="transition-transform hover:scale-110"
            >
              <svg
                className={cn(
                  'h-7 w-7 transition-colors',
                  star <= (hoveredStar || rating) ? 'text-amber-400' : 'text-gray-700'
                )}
                viewBox="0 0 24 24"
                fill="currentColor"
              >
                <polygon points="12,2 15.09,8.26 22,9.27 17,14.14 18.18,21.02 12,17.77 5.82,21.02 7,14.14 2,9.27 8.91,8.26" />
              </svg>
            </button>
          ))}
        </div>
      </div>

      {/* Text */}
      <div>
        <label className="block text-xs font-semibold uppercase tracking-wider text-gray-500 mb-2">
          Your Review
        </label>
        <textarea
          value={text}
          onChange={(e) => setText(e.target.value)}
          placeholder="Share your experience..."
          rows={3}
          className="w-full rounded-xl border border-white/10 bg-white/5 px-4 py-3 text-sm text-white placeholder:text-gray-600 outline-none focus:border-violet-500/50 focus:ring-1 focus:ring-violet-500/20 resize-none"
        />
      </div>

      {/* Actions */}
      <div className="flex justify-end gap-2">
        <button
          type="button"
          onClick={onClose}
          className="rounded-lg px-4 py-2 text-sm text-gray-500 hover:text-gray-300 transition-colors"
        >
          Cancel
        </button>
        <button
          type="submit"
          disabled={rating === 0 || !text.trim()}
          className="rounded-lg bg-violet-600 px-5 py-2 text-sm font-semibold text-white transition-colors hover:bg-violet-500 disabled:opacity-50 disabled:cursor-not-allowed"
        >
          Submit Review
        </button>
      </div>
    </motion.form>
  );
}
