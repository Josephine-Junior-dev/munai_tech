import { createClient } from '@supabase/supabase-js'

// Read the existing shared Garage Operations config.js.
const config = window.SELLBOT_CONFIG || {}
const url = config.SUPABASE_URL
const anonKey = config.SUPABASE_ANON_KEY

export const supabaseConfigured = Boolean(url && anonKey)
export const supabase = supabaseConfigured ? createClient(url, anonKey) : null
