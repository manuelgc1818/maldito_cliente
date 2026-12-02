import { createClient } from 'jsr:@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': Deno.env.get('SITE_URL') ?? 'http://127.0.0.1:5173',
  'Access-Control-Allow-Headers': 'authorization, content-type, x-local-development',
  'Content-Type': 'application/json',
}
const recentRequests = new Map<string, number>()

function response(body: Record<string, string>, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: corsHeaders })
}

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders })
  if (request.method !== 'POST') return response({ error: 'Method not allowed.' }, 405)
  const origin = request.headers.get('origin')
  const localRequest = request.headers.get('x-local-development') === 'true'
  if (origin && origin !== corsHeaders['Access-Control-Allow-Origin']) return response({ error: 'Origin not allowed.' }, 403)
  if (!localRequest && !Deno.env.get('TURNSTILE_SECRET_KEY')) return response({ error: 'Contact requests are not enabled for production yet.' }, 503)
  const address = request.headers.get('x-forwarded-for') ?? 'unknown'
  const lastRequest = recentRequests.get(address) ?? 0
  if (Date.now() - lastRequest < 60_000) return response({ error: 'Please wait before sending another request.' }, 429)
  const body = await request.json().catch(() => null)
  if (!body || typeof body.name !== 'string' || typeof body.email !== 'string' || typeof body.subject !== 'string' || typeof body.message !== 'string') return response({ error: 'Invalid request.' }, 400)
  if (body.name.trim().length < 1 || body.name.length > 150 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(body.email) || body.subject.trim().length < 1 || body.subject.length > 200 || body.message.trim().length < 10 || body.message.length > 3000) return response({ error: 'Please review the form fields.' }, 400)
  const client = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!)
  const { error } = await client.from('contact_requests').insert({ name: body.name.trim(), email: body.email.trim().toLowerCase(), company_name: typeof body.companyName === 'string' ? body.companyName.trim().slice(0, 150) || null : null, subject: body.subject.trim(), message: body.message.trim(), selected_plan: ['starter', 'professional', 'enterprise'].includes(body.selectedPlan) ? body.selectedPlan : null })
  if (error) return response({ error: 'Unable to save the request.' }, 500)
  recentRequests.set(address, Date.now())
  return response({ message: 'Request received.' }, 201)
})
