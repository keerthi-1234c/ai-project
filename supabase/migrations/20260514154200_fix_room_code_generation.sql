-- Fix room_code generation for interviews table
-- Remove the problematic default and add a function to generate room codes

-- First, drop the existing column if it exists
ALTER TABLE public.interviews DROP COLUMN IF EXISTS room_code;

-- Add the column back with a simpler default
ALTER TABLE public.interviews ADD COLUMN room_code TEXT UNIQUE DEFAULT substring(md5(random()::text), 1, 12);

-- Create a function to generate better room codes
CREATE OR REPLACE FUNCTION public.generate_room_code()
RETURNS TEXT
LANGUAGE sql
VOLATILE
AS $$
  SELECT upper(substring(md5(random()::text || clock_timestamp()::text), 1, 8));
$$;

-- Update existing rows to have room codes
UPDATE public.interviews SET room_code = public.generate_room_code() WHERE room_code IS NULL;