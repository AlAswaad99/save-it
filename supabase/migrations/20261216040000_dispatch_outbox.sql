-- T10.4. Claim outbox rows once, retry failures, and call dispatch.
-- The edge function holds DISPATCH_SECRET. Vault holds dispatch_url and dispatch_secret.
-- Those two vault secrets are set on the hosted project, not in this migration.

create extension if not exists supabase_vault with schema vault;

create or replace function public.outbox_backoff(attempt integer)
returns interval
language sql
immutable
as $$
  select case attempt
    when 1 then interval '1 minute'
    when 2 then interval '5 minutes'
    when 3 then interval '15 minutes'
    else interval '1 hour'
  end;
$$;

revoke all on function public.outbox_backoff(integer) from public, anon, authenticated;

create or replace function public.claim_outbox(batch_size integer default 20)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  found jsonb;
  limited integer;
begin
  limited := least(greatest(coalesce(batch_size, 20), 1), 100);

  update public.outbox
  set
    state = 'failed',
    last_error = coalesce(outbox.last_error, 'attempt limit')
  where outbox.state = 'pending'
    and outbox.attempts >= 5
    and outbox.next_attempt_at <= now();

  with picked as (
    select outbox.id
    from public.outbox
    where outbox.state = 'pending'
      and outbox.next_attempt_at <= now()
      and outbox.attempts < 5
    order by outbox.created_at
    for update skip locked
    limit limited
  ),
  claimed as (
    update public.outbox
    set
      attempts = outbox.attempts + 1,
      next_attempt_at = now() + public.outbox_backoff(outbox.attempts + 1)
    from picked
    where outbox.id = picked.id
    returning
      outbox.id,
      outbox.channel,
      outbox.recipient_user_id,
      outbox.template,
      outbox.payload,
      outbox.attempts
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', claimed.id,
    'channel', claimed.channel,
    'recipient_user_id', claimed.recipient_user_id,
    'template', claimed.template,
    'payload', claimed.payload,
    'attempts', claimed.attempts
  )), '[]'::jsonb)
  into found
  from claimed;

  return found;
end;
$$;

comment on function public.claim_outbox(integer) is
  'Lease pending outbox rows for dispatch. A second call skips rows still inside their backoff.';

revoke all on function public.claim_outbox(integer) from public, anon, authenticated;
grant execute on function public.claim_outbox(integer) to service_role;

create or replace function public.finish_outbox(
  outbox_id uuid,
  succeeded boolean,
  error_text text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if succeeded then
    update public.outbox
    set
      state = 'sent',
      sent_at = now(),
      last_error = null
    where outbox.id = finish_outbox.outbox_id
      and outbox.state = 'pending';
    return;
  end if;

  update public.outbox
  set
    last_error = left(coalesce(finish_outbox.error_text, 'send failed'), 500),
    state = case
      when outbox.attempts >= 5 then 'failed'::public.outbox_state
      else 'pending'::public.outbox_state
    end
  where outbox.id = finish_outbox.outbox_id
    and outbox.state = 'pending';
end;
$$;

comment on function public.finish_outbox(uuid, boolean, text) is
  'Mark a claimed row sent, or keep it pending until five attempts have failed. A sent row stays sent.';

revoke all on function public.finish_outbox(uuid, boolean, text) from public, anon, authenticated;
grant execute on function public.finish_outbox(uuid, boolean, text) to service_role;

create or replace function public.dispatch_outbox()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  dispatch_url text;
  dispatch_secret text;
begin
  if not exists (
    select 1
    from public.outbox
    where outbox.state = 'pending'
      and outbox.next_attempt_at <= now()
      and outbox.attempts < 5
  ) then
    return;
  end if;

  begin
    select decrypted_secret
    into dispatch_url
    from vault.decrypted_secrets
    where name = 'dispatch_url';

    select decrypted_secret
    into dispatch_secret
    from vault.decrypted_secrets
    where name = 'dispatch_secret';
  exception
    when others then
      return;
  end;

  if dispatch_url is null or dispatch_secret is null or dispatch_url = '' then
    return;
  end if;

  perform net.http_post(
    url := dispatch_url,
    body := '{}'::jsonb,
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-dispatch-secret', dispatch_secret
    )
  );
end;
$$;

comment on function public.dispatch_outbox() is
  'POST the dispatch edge function when a row is due. No-ops until the vault secrets exist.';

revoke all on function public.dispatch_outbox() from public, anon, authenticated;

select cron.schedule(
  'dispatch_outbox',
  '* * * * *',
  $$select public.dispatch_outbox()$$
);
