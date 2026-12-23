"use client";

import { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { Star, MessageSquare, MapPin, Search, RefreshCw } from 'lucide-react';
import Link from 'next/link';
import { api, errorMessage } from '../../lib/api';
import { useAuth } from '../../context/AuthContext';
import { useI18n } from '../../i18n/LanguageProvider';

const fadeUp = {
  hidden: { opacity: 0, y: 20 },
  show: { opacity: 1, y: 0, transition: { type: 'spring', stiffness: 85, damping: 18 } },
};

const staggerGrid = {
  hidden: {},
  show: { transition: { staggerChildren: 0.08, delayChildren: 0.1 } },
};

function ReviewCard({ review, type }) {
  const { t, formatDate } = useI18n();
  const isVendor = type === 'vendor';
  return (
    <motion.div
      variants={fadeUp}
      whileHover={{ y: -5 }}
      className="panel p-5 bg-white border border-stone-200/60 shadow-sm relative overflow-hidden group flex flex-col h-full"
    >
      <div className="absolute top-0 right-0 w-24 h-24 bg-[radial-gradient(ellipse_at_top_right,rgba(249,115,22,0.08),transparent)] pointer-events-none" />
      
      <div className="flex items-start justify-between mb-4 relative z-10">
        <div>
          <h3 className="font-extrabold text-stone-900 text-sm">{review.author_name}</h3>
          <span className="text-[10px] text-stone-400 font-medium">
            {formatDate(review.created_at)}
          </span>
        </div>
        <span className="star-badge flex items-center gap-1 shadow-sm px-2 py-1">
          <Star size={11} className="fill-brand-500 text-brand-500" />
          {Number(review.rating_value || 0).toFixed(1)}
        </span>
      </div>

      <p className="text-stone-600 text-sm leading-relaxed mb-5 flex-1 relative z-10 break-words">
        <span className="text-xl text-stone-200 font-serif leading-none absolute -top-1 -left-2">"</span>
        {review.review_text}
      </p>

      {isVendor && (
        <div className="mt-auto pt-4 border-t border-stone-100 flex items-center justify-between relative z-10">
          <Link href={`/vendor/${review.vendor_id}`} className="flex items-center gap-1.5 overflow-hidden min-w-0 hover:text-brand-600 py-1">
            <MapPin size={13} className="text-brand-500 flex-shrink-0" />
            <span className="text-xs font-bold text-stone-800 truncate">{review.vendor_name || t('reviewsPage.premiumGem')}</span>
          </Link>
          {review.city_name && review.city_slug && (
            <Link 
              href={`/city/${review.city_slug}`} 
              className="text-[10px] font-bold bg-brand-50 text-brand-600 px-2 py-0.5 rounded-full whitespace-nowrap hover:bg-brand-100 transition-colors"
            >
              {review.city_name}
            </Link>
          )}
        </div>
      )}
    </motion.div>
  );
}

export default function ReviewsPage() {
  const [activeTab, setActiveTab] = useState('vendor'); // 'vendor' or 'site'
  const [vendorReviews, setVendorReviews] = useState([]);
  const [siteReviews, setSiteReviews] = useState([]);
  const [loading, setLoading] = useState(true);

  // Site review form state
  const [showForm, setShowForm] = useState(false);
  const [formName, setFormName] = useState("");
  const [formText, setFormText] = useState("");
  const [formRating, setFormRating] = useState(5);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [formMsg, setFormMsg] = useState("");
  const [formFailed, setFormFailed] = useState(false);

  const { user } = useAuth();
  const { t, locale } = useI18n();
  const [loadError, setLoadError] = useState(null);
  const [attempt, setAttempt] = useState(0);

  useEffect(() => {
    let alive = true;
    setLoading(true);
    setLoadError(null);
    Promise.all([api('/api/vendor-reviews', { auth: false }), api('/api/site-reviews', { auth: false })])
      .then(([v, s]) => {
        if (!alive) return;
        setVendorReviews(v.reviews || []);
        setSiteReviews(s.site_reviews || []);
      })
      .catch((e) => alive && setLoadError(e))
      .finally(() => alive && setLoading(false));
    return () => { alive = false; };
  }, [attempt]);

  useEffect(() => {
    if (user && !formName) setFormName(user.name || '');
  }, [user]); // eslint-disable-line react-hooks/exhaustive-deps

  const submitSiteReview = async (e) => {
    e.preventDefault();
    if (isSubmitting) return;
    setIsSubmitting(true);
    setFormMsg("");
    setFormFailed(false);
    try {
      const data = await api('/api/site-reviews', {
        method: 'POST',
        body: {
          author_name: formName.trim(),
          review_text: formText.trim(),
          rating_value: formRating,
        },
      });
      // The server's thank-you is English; other languages show their own.
      setFormMsg((locale === 'en' && data.message) || t('reviewsPage.form.thanks'));
      setFormText("");
      setFormRating(5);

      // Refresh site reviews (new reviews are moderated, so it may not be listed yet)
      api('/api/site-reviews', { auth: false }).then((res) => setSiteReviews(res.site_reviews || [])).catch(() => {});

      setTimeout(() => {
        setFormMsg("");
        setShowForm(false);
      }, 5000);
    } catch (err) {
      setFormFailed(true);
      setFormMsg(errorMessage(err, { default: t('reviewsPage.form.failed') }));
    } finally {
      setIsSubmitting(false);
    }
  };

  const currentReviews = activeTab === 'vendor' ? vendorReviews : siteReviews;

  return (
    <div className="min-h-screen bg-stone-50 pt-24 pb-20">
      
      {/* Header section */}
      <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 mb-12 text-center">
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.5 }}>
          <span className="eyebrow mb-4 inline-block bg-white border border-stone-200/60 shadow-sm text-stone-600">
            <MessageSquare size={12} className="inline mr-1 -mt-0.5 text-brand-500" /> {t('reviewsPage.eyebrow')}
          </span>
          <h1 className="text-4xl sm:text-5xl font-extrabold text-stone-900 leading-tight mb-4 tracking-tight">
            {t.rich('reviewsPage.title', { hl: (text) => <span className="text-brand-500">{text}</span> })}
          </h1>
          <p className="text-stone-500 text-sm max-w-lg mx-auto leading-relaxed">
            {t('reviewsPage.subtitle')}
          </p>
        </motion.div>
      </div>

      <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8">
        
        {/* Tabs & Actions */}
        <div className="flex flex-col sm:flex-row items-center justify-between gap-4 mb-8 bg-white p-3 rounded-2xl shadow-sm border border-stone-100">
          <div className="flex bg-stone-100 p-1 rounded-xl w-full sm:w-auto">
            <button
              onClick={() => setActiveTab('vendor')}
              className={`flex-1 sm:flex-none px-6 py-2.5 rounded-lg text-sm font-bold transition-all ${
                activeTab === 'vendor' ? 'bg-white text-stone-900 shadow-sm' : 'text-stone-500 hover:text-stone-700'
              }`}
            >
              {t('reviewsPage.tabs.vendor')}
            </button>
            <button
              onClick={() => setActiveTab('site')}
              className={`flex-1 sm:flex-none px-6 py-2.5 rounded-lg text-sm font-bold transition-all ${
                activeTab === 'site' ? 'bg-white text-stone-900 shadow-sm' : 'text-stone-500 hover:text-stone-700'
              }`}
            >
              {t('reviewsPage.tabs.site')}
            </button>
          </div>

          {activeTab === 'site' && !showForm && (
            <button 
              onClick={() => setShowForm(true)}
              className="btn-primary whitespace-nowrap text-sm h-[44px] w-full sm:w-auto justify-center"
            >
              {t('reviewsPage.leaveReview')}
            </button>
          )}
        </div>

        {/* Leave Site Review Form */}
        <AnimatePresence>
          {showForm && activeTab === 'site' && (
            <motion.div
              initial={{ opacity: 0, height: 0 }}
              animate={{ opacity: 1, height: 'auto' }}
              exit={{ opacity: 0, height: 0 }}
              className="mb-10 overflow-hidden"
            >
              <form onSubmit={submitSiteReview} className="panel p-6 sm:p-8 bg-white border-brand-100 ring-4 ring-brand-50/50 max-w-2xl mx-auto">
                <h3 className="text-lg font-extrabold text-stone-900 mb-5">{t('reviewsPage.form.title')}</h3>
                
                {formMsg && (
                  <div role="status" className={`mb-4 p-3 rounded-xl text-sm font-bold border ${formFailed ? 'bg-red-50 text-red-600 border-red-100' : 'bg-green-50 text-green-700 border-green-200'}`}>
                    {formMsg}
                  </div>
                )}
                
                <div className="space-y-4">
                  <div className="flex items-center gap-3">
                    <span className="text-sm font-bold text-stone-700">{t('reviewsPage.form.rating')}</span>
                    <div className="flex gap-1">
                      {[1,2,3,4,5].map(star => (
                        <button
                          key={star}
                          type="button"
                          onClick={() => setFormRating(star)}
                          className="p-1 outline-none hover:scale-110 transition-transform"
                        >
                          <Star size={20} className={`transition-colors ${formRating >= star ? 'fill-brand-500 text-brand-500' : 'fill-stone-100 text-stone-200'}`} />
                        </button>
                      ))}
                    </div>
                  </div>
                  
                  <input
                    required
                    type="text"
                    maxLength={100}
                    aria-label={t('reviewsPage.form.nameLabel')}
                    placeholder={t('reviewsPage.form.namePlaceholder')}
                    value={formName}
                    onChange={e => setFormName(e.target.value)}
                    className="w-full bg-stone-50 border border-stone-200 rounded-xl px-4 py-3 text-sm font-medium focus:outline-none focus:border-brand-500 focus:ring-4 focus:ring-brand-500/10 transition-all"
                  />
                  
                  <textarea
                    required
                    maxLength={1000}
                    aria-label={t('reviewsPage.form.textLabel')}
                    placeholder={t('reviewsPage.form.textPlaceholder')}
                    value={formText}
                    onChange={e => setFormText(e.target.value)}
                    className="w-full min-h-[100px] resize-none bg-stone-50 border border-stone-200 rounded-xl px-4 py-3 text-sm font-medium focus:outline-none focus:border-brand-500 focus:ring-4 focus:ring-brand-500/10 transition-all"
                  />
                  
                  <div className="flex justify-end gap-3 pt-2">
                    <button type="button" onClick={() => setShowForm(false)} className="px-5 py-2.5 rounded-xl text-sm font-bold text-stone-500 hover:bg-stone-100 transition-colors">
                      {t('common.cancel')}
                    </button>
                    <button type="submit" disabled={isSubmitting} className="btn-primary text-sm h-[44px]">
                      {isSubmitting ? t('reviewsPage.form.submitting') : t('reviewsPage.form.submit')}
                    </button>
                  </div>
                </div>
              </form>
            </motion.div>
          )}
        </AnimatePresence>

        {/* Reviews Grid */}
        {loading ? (
          <div className="flex justify-center py-20">
            <motion.div animate={{ rotate: 360 }} transition={{ duration: 1, repeat: Infinity, ease: 'linear' }} className="w-10 h-10 border-2 border-brand-500 border-t-transparent rounded-full" />
          </div>
        ) : loadError ? (
          <div className="panel p-12 text-center bg-white max-w-2xl mx-auto">
            <p className="text-stone-500 text-sm mb-5">{errorMessage(loadError)}</p>
            <button type="button" onClick={() => setAttempt((a) => a + 1)} className="btn-primary"><RefreshCw size={15} /> {t('common.tryAgain')}</button>
          </div>
        ) : (
          <AnimatePresence mode="wait">
            {currentReviews.length === 0 ? (
              <motion.div
                key="empty"
                initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}
                className="panel p-16 text-center border-dashed bg-white max-w-2xl mx-auto"
              >
                <div className="w-12 h-12 rounded-full bg-stone-50 border border-stone-200/85 flex items-center justify-center mx-auto mb-4">
                  <Search size={20} className="text-stone-400" />
                </div>
                <h3 className="font-extrabold text-stone-900 text-lg mb-2">{t('reviewsPage.empty.title')}</h3>
                <p className="text-stone-400 text-sm">
                  {activeTab === 'vendor' ? t('reviewsPage.empty.vendor') : t('reviewsPage.empty.site')}
                </p>
              </motion.div>
            ) : (
              <motion.div
                key={activeTab}
                initial="hidden"
                animate="show"
                exit={{ opacity: 0, transition: { duration: 0.1 } }}
                variants={staggerGrid}
                className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6"
              >
                {currentReviews.map(rev => (
                  <ReviewCard key={rev.id} review={rev} type={activeTab} />
                ))}
              </motion.div>
            )}
          </AnimatePresence>
        )}
      </div>
    </div>
  );
}
