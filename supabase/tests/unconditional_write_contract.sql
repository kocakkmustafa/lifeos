-- L2-148: no function of the application schemas updates or deletes without a
-- condition.
--
-- An API connection can run with the module safeupdate, which refuses such a
-- statement, also inside a function that runs with its owner's rights. The
-- function would then work from psql and from a job, and fail for its caller. A
-- write that means the single row or every row says so in its WHERE.
--
-- Read from the text of every function, not only of those the API can call:
-- one that a job calls today can be called by an RPC tomorrow. The reader knows
-- nested statements and text that is executed; that it finds them is tried first.
\set ON_ERROR_STOP on

BEGIN;

CREATE FUNCTION pg_temp.unconditional_writes(body text) RETURNS SETOF text
LANGUAGE plpgsql AS $reader$
DECLARE
  -- Comments go; a quoted text stays whole, so that a "--" in it is no comment.
  t text := regexp_replace(lower(body), $re$('([^']|'')*')|--[^\n]*|/\*([^*]|\*+[^*/])*\*+/$re$, '\1 ', 'g');
  before text;
  part text;
  found text;
BEGIN
  -- A quoted text can be a statement for EXECUTE.
  FOR part IN SELECT m[1] FROM regexp_matches(t, $re$'(([^']|'')*)'$re$, 'g') AS m LOOP
    IF part ~ '(update|delete)\s' THEN
      RETURN QUERY SELECT * FROM pg_temp.unconditional_writes(replace(part, '''''', ''''));
    END IF;
  END LOOP;
  t := regexp_replace(t, $re$'([^']|'')*'$re$, ' $ ', 'g');
  -- From the innermost bracket outwards: a WHERE inside a bracket is not the
  -- condition of the statement around it.
  LOOP
    FOR part IN
      SELECT s FROM (SELECT m[1] AS inner_text FROM regexp_matches(t, '\(([^()]*)\)', 'g') AS m
                     UNION ALL SELECT t WHERE t !~ '\([^()]*\)') x,
             regexp_split_to_table(x.inner_text, ';') AS s
    LOOP
      found := substring(part FROM '\m(?:update\s+(?:only\s+)?\S+(?:\s+(?:as\s+)?[^\s=]+)?\s+set|delete\s+from)\M.*');
      IF found IS NOT NULL AND found !~ '\mwhere\M' THEN
        RETURN NEXT left(regexp_replace(btrim(found), '\s+', ' ', 'g'), 100);
      END IF;
    END LOOP;
    before := t;
    t := regexp_replace(t, '\([^()]*\)', ' $ ', 'g');
    EXIT WHEN t = before;
  END LOOP;
END
$reader$;

DO $$
DECLARE
  sample record;
  n integer;
BEGIN
  FOR sample IN SELECT * FROM (VALUES
    (1, 'begin update s.t set a = 1; end'),
    (1, 'begin update only s.t as x set a = 1 returning a into b; end'),
    (1, 'begin delete from s.t; end'),
    (1, 'begin delete from s.t using s.u returning a; end'),
    -- The condition belongs to somebody else.
    (1, 'begin update s.t set a = (select b from s.u where c); end'),
    (1, 'begin update s.t set a = 1; delete from s.t where b; end'),
    (1, 'begin update s.t set a = 1 -- where b' || chr(10) || '; end'),
    (1, 'begin update s.t set a = 1 /* where b */; end'),
    (1, 'begin update s.t set a = '' where ''; end'),
    -- Nested, and as a text.
    (1, 'with gone as (delete from s.t returning a) select count(*) from gone where a'),
    (1, 'begin execute ''delete from s.t''; end'),
    (1, 'begin execute format(''update %I.%I set %s'', a, b, c); end'),
    (2, 'begin update s.t set a = 1; delete from s.u; end'),
    -- What is meant is said.
    (0, 'begin update s.t set a = 1 where singleton; end'),
    (0, 'begin update s.t x set a = x.a + f(1) from s.u where x.b = u.b; end'),
    (0, 'with gone as (delete from s.t where a returning b) select * from gone'),
    (0, 'begin insert into s.t as c values (1) on conflict (a) do update set b = c.b + 1; end'),
    (0, 'begin select * into r from s.t for update; r.a := 1; end'),
    (0, 'begin if tg_op = ''UPDATE'' then return new; end if; end -- delete from s.t')
  ) AS v(expected, body) LOOP
    SELECT count(*) INTO n FROM pg_temp.unconditional_writes(sample.body);
    IF n <> sample.expected THEN
      RAISE EXCEPTION 'the reader finds % instead of % in: %', n, sample.expected, sample.body;
    END IF;
  END LOOP;
END
$$;

DO $$
DECLARE
  bad text;
  looked integer;
BEGIN
  SELECT string_agg(format('%s: %s', p.oid::regprocedure, w), E'\n  ' ORDER BY p.oid::regprocedure::text), count(DISTINCT p.oid)
    INTO bad, looked
    FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    LEFT JOIN LATERAL pg_temp.unconditional_writes(concat(p.prosrc, ' ', pg_get_function_sqlbody(p.oid))) w ON true
   WHERE (n.nspname = 'public' OR n.nspname LIKE '%\_private')
     AND w IS NOT NULL
     AND NOT EXISTS (SELECT 1 FROM pg_depend d
                      WHERE d.classid = 'pg_proc'::regclass AND d.objid = p.oid AND d.deptype = 'e');
  IF looked > 0 THEN
    RAISE EXCEPTION E'% function(s) update or delete without a condition:\n  %', looked, bad;
  END IF;
END
$$;
\echo 'PASS no function updates or deletes without a condition'

ROLLBACK;
