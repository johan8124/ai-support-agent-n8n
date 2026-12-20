create extension if not exists vector;

create table if not exists public.documents (
  id bigserial primary key,
  content text,
  metadata jsonb,
  embedding vector(768)
);

drop function if exists match_documents(vector, float, int);

create or replace function match_documents (
  query_embedding vector(768),
  match_count int default null,
  filter jsonb default '{}'
)
returns table (
  id bigint,
  content text,
  metadata jsonb,
  similarity float
)
language plpgsql
as $$
#variable_conflict use_column
begin
  return query
  select
    documents.id,
    documents.content,
    documents.metadata,
    1 - (documents.embedding <=> query_embedding) as similarity
  from documents
  where metadata @> filter
  order by documents.embedding <=> query_embedding
  limit match_count;
end;
$$;

create table if not exists public.support_audit_log (
  id bigserial primary key,
  created_at timestamptz default now(),
  session_id text,
  user_question text,
  ai_answer text,
  escalated boolean
);

grant select, insert, update, delete on table public.documents to service_role;
grant usage, select on sequence public.documents_id_seq to service_role;
grant select, insert on table public.support_audit_log to service_role;
grant usage, select on sequence public.support_audit_log_id_seq to service_role;

notify pgrst, 'reload schema';
