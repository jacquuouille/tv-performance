-- Fails if an airing with viewers in fct_ratings has no 4+ row in rpt_ratings_by_target.

select f.rating_id
from {{ ref('fct_ratings') }} as f
left join {{ ref('rpt_ratings_by_target') }} as t
    on f.rating_id = t.rating_id
    and t.target = '4+'
where f.num_viewers is not null
  and t.rating_id is null