import { Star } from 'lucide-react';

export default function StarRow({ value = 0, size = 14, onDark = false }) {
  return (
    <div className="flex items-center" aria-hidden="true">
      {[1, 2, 3, 4, 5].map(star => (
        <Star
          key={star}
          size={size}
          className={Math.round(value) >= star ? "fill-brand-500 text-brand-500" : onDark ? "fill-stone-700 text-stone-700" : "fill-stone-100 text-stone-200"}
        />
      ))}
    </div>
  );
}
