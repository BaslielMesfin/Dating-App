-- ============================================
-- SEED DATA: Interests table + Storage bucket
-- Run this in Supabase Dashboard → SQL Editor
-- ============================================

-- 1. Seed the interests table (using gen_random_uuid() for UUID id column)
INSERT INTO interests (id, name, category, emoji) VALUES
  -- Lifestyle
  (gen_random_uuid(), 'Coffee', 'Lifestyle', '☕'),
  (gen_random_uuid(), 'Travel', 'Lifestyle', '✈️'),
  (gen_random_uuid(), 'Cooking', 'Lifestyle', '🍳'),
  (gen_random_uuid(), 'Wine', 'Lifestyle', '🍷'),
  (gen_random_uuid(), 'Plant Parent', 'Lifestyle', '🌿'),
  (gen_random_uuid(), 'Foodie', 'Lifestyle', '🍽️'),
  -- Arts & Culture
  (gen_random_uuid(), 'Painting', 'Arts & Culture', '🎨'),
  (gen_random_uuid(), 'Theater', 'Arts & Culture', '🎭'),
  (gen_random_uuid(), 'Live Music', 'Arts & Culture', '🎵'),
  (gen_random_uuid(), 'Reading', 'Arts & Culture', '📚'),
  (gen_random_uuid(), 'Photography', 'Arts & Culture', '📸'),
  (gen_random_uuid(), 'Poetry', 'Arts & Culture', '✍️'),
  -- Movement
  (gen_random_uuid(), 'Running', 'Movement', '🏃'),
  (gen_random_uuid(), 'Yoga', 'Movement', '🧘'),
  (gen_random_uuid(), 'Climbing', 'Movement', '🧗'),
  (gen_random_uuid(), 'Tennis', 'Movement', '🎾'),
  (gen_random_uuid(), 'Hiking', 'Movement', '🥾'),
  (gen_random_uuid(), 'Gym', 'Movement', '💪'),
  -- Social
  (gen_random_uuid(), 'Volunteering', 'Social', '🤝'),
  (gen_random_uuid(), 'Board Games', 'Social', '🎲'),
  (gen_random_uuid(), 'Movies', 'Social', '🎬'),
  (gen_random_uuid(), 'Nightlife', 'Social', '🌙'),
  (gen_random_uuid(), 'Faith', 'Social', '🙏'),
  (gen_random_uuid(), 'Tech', 'Social', '💻')
ON CONFLICT (id) DO NOTHING;

-- 2. Create the photos storage bucket (if it doesn't exist)
-- NOTE: This must be done in Supabase Dashboard → Storage → Create Bucket
-- Bucket name: photos
-- Public: Yes
-- Allowed MIME types: image/jpeg, image/png, image/webp
-- Max file size: 5MB

-- 3. Storage RLS policies (run after creating the bucket in Dashboard)
-- Allow authenticated users to upload to their own folder
CREATE POLICY "Users can upload their own photos"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'photos' AND (storage.foldername(name))[1] = auth.uid()::text);

-- Allow anyone to view photos (for profile viewing)
CREATE POLICY "Anyone can view photos"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'photos');

-- Allow users to delete their own photos
CREATE POLICY "Users can delete their own photos"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'photos' AND (storage.foldername(name))[1] = auth.uid()::text);

-- Allow users to update their own photos
CREATE POLICY "Users can update their own photos"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'photos' AND (storage.foldername(name))[1] = auth.uid()::text);
