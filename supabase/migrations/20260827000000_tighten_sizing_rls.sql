-- Tighten public access: anonymous clients may create sessions/measurements for
-- checkout-style flows, but only authenticated users can read their own history.

drop policy if exists "anon read sessions" on public.sizing_sessions;
drop policy if exists "anon read measurements" on public.measurements;

-- Prevent anonymous measurements from being attached to an authenticated user's
-- private session. Anonymous sessions have user_id = null.
drop policy if exists "anon insert measurements" on public.measurements;
create policy "anon insert measurements for anonymous sessions" on public.measurements
  for insert to anon with check (
    session_id in (
      select id from public.sizing_sessions where user_id is null
    )
  );

-- Authenticated users can insert measurements only for their own sessions.
create policy "users insert own measurements" on public.measurements
  for insert to authenticated with check (
    session_id in (
      select id from public.sizing_sessions where user_id = auth.uid()
    )
  );
