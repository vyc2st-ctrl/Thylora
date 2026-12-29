-- Every place the record names a person. Put the name (and its spellings, split by |) in the first line.
-- Run it before writing to, for, or about anybody. The number of rows here is "found" in the Key (custody 1052).
with p as (select 'NAME|OTHER SPELLING' as who),
t as (select format('%I.%I', n.nspname, c.relname) as place from pg_class c join pg_namespace n on n.oid = c.relnamespace
      where c.relkind = 'r' and n.nspname in ('public', 'thylora_internal')),
x as (select place, query_to_xml(format('select substring(r::text from %L) as s from %s r where r::text ~* %L',
        '(?i).{0,200}(?:' || who || ').{0,250}', place, who), false, false, '') as hits from t, p)
select place, cardinality(xpath('//*[local-name()="s"]', hits)) as rows_here,
       array_to_string(xpath('//*[local-name()="s"]/text()', hits), ' ## ') as what_it_says
from x where cardinality(xpath('//*[local-name()="s"]', hits)) > 0 order by rows_here desc;
