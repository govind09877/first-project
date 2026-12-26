select * from movie_pd
-- which genere make most profit and most return in budget 
select "genres","revenue","original_title"
from "movie_pd"

order by "revenue" desc
-- 
SELECT
    m.title,
    (g.genre ->> 'id')::int AS genre_id,
    g.genre ->> 'name'      AS genre_name
FROM movie_pd AS m
CROSS JOIN LATERAL jsonb_array_elements(m.genres::jsonb) AS g(genre);
--
SELECT
    genres::jsonb -> 0 ->> 'name' AS genre_1,
    genres::jsonb -> 1 ->> 'name' AS genre_2,
    genres::jsonb -> 2 ->> 'name' AS genre_3
FROM movie_pd
commit;
select "genre_1"
from movie_pd
COMMIT;
SELECT genre_1, genre_2, genre_3
FROM movie_pd
LIMIT 10;
ALTER TABLE movie_pd
    ADD COLUMN IF NOT EXISTS genre_1 text,
    ADD COLUMN IF NOT EXISTS genre_2 text,
    ADD COLUMN IF NOT EXISTS genre_3 text;

UPDATE movie_pd
SET genre_1 = genres::jsonb -> 0 ->> 'name',
    genre_2 = genres::jsonb -> 1 ->> 'name',
    genre_3 = genres::jsonb -> 2 ->> 'name';


--
select "original_title"
from "movie_pd"

order by "revenue" desc
----
select "id" , count(*)
from "movie_pd"
group by "id"
having COUNT(*)>1
----



delete from
 "movie_pd"
where ctid in
 (select ctid 
  from
   (select ctid ,
     row_number() over (partition by "id" order by ctid ) as rn 
	 from "movie_pd") t
	 where rn>1)
select * from movie_pd
---
begin ;
alter table "movie_pd"
drop column "genres";
rollback;
ROLLBACK;
select * from "movie_pd"
-------- final solution
select genre_1,
 count(*) as movie_number,
 sum(revenue) as total_revenue
 from movie_pd
 group by genre_1
 order by total_revenue desc;
 -- q2 top 10 profit movie
 select original_title ,
  revenue - budget as total_profit,
  round((revenue - budget )* 100/budget,2) as total_profit_persentage
 from movie_pd 
 where budget> 0 	and revenue > 0
 order by total_profit desc
 limit 10
--least 10
select original_title ,
  revenue - budget as total_profit,
  round((revenue - budget )* 100/budget,2) as total_profit_persentage
 from movie_pd 
 where budget> 0 	and revenue > 0
 order by total_profit asc
 limit 10
 --- roi best
 select original_title ,
  revenue - budget as total_profit,
  round((revenue - budget )* 100/budget,2) as total_profit_persentage,
  round(revenue - budget/budget,2) as roi
 from movie_pd 
 where budget> 0 	and revenue > 0
 order by roi desc
 limit 10
 --- Does a higher budget always mean higher revenue?
 select original_title,budget,revenue, revenue - budget as total_profit,
  round((revenue - budget )* 100/budget,2) as total_profit_persentage
 from movie_pd
  where budget> 0
 order by budget DEsc
 -- removing outliers
 SELECT
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY budget) AS q1,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY budget) AS q3,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY budget)
      - PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY budget) AS iqr
FROM movie_pd
WHERE budget > 0;




 WITH stats AS (
    SELECT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY budget) AS q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY budget) AS q3
    FROM movie_pd
    WHERE budget > 0
)
SELECT m.*
FROM movie_pd m, stats s
WHERE m.budget > 0
  AND m.budget BETWEEN s.q1 - 1.5 * (s.q3 - s.q1)
                   AND s.q3 + 1.5 * (s.q3 - s.q1);


CREATE TABLE movie_clean AS
WITH stats AS (
    SELECT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY budget) AS q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY budget) AS q3
    FROM movie_pd
    WHERE budget > 0
)
SELECT m.*
FROM movie_pd m, stats s
WHERE m.budget > 0
  AND m.budget BETWEEN s.q1 - 1.5 * (s.q3 - s.q1)
                   AND s.q3 + 1.5 * (s.q3 - s.q1);
--What is the average budget vs average revenue per genre?
-- avrage budget per genre
select avg(budget) as avg_budget  , genre_1 
from movie_clean
group by "genre_1"
order by avg_budget desc
-- avrage revenue per genre
select avg(revenue)as avg_revenue,genre_1
from movie_clean
group by genre_1
order by avg_revenue desc
----  NOTE = ACCORDING TO THIS DATA ANIMATION HAS HIGH BUDGET BUT IT GIVE HIGH REVENUE
-----       AND AFTER THAT ADVANTURE AND ACTION HAVE 2 AND 3 POSN FOREIGN AND TV MOVIES COUNTAIN LAST 2 GENRE IN  BUDGET
-----    FAMILY AND ADVANTURE ARE COUNTAIN 2 3 POSITION AND TV AND FOREIGH COUNTAIN LAST 2 POSN

select * from movie_clean

-- Q - Which genre has the most movies?
select count(genre_1) as no_movies,genre_1
from movie_clean 
group by genre_1
order by no_movies desc

-- Which genre has the highest average rating?
select genre_1,avg(vote_average) as avrage_rating
from movie_clean
group by genre_1 
order by avrage_rating desc

--Which genre is the riskiest (most flops)?
ALTER TABLE movie_clean
ADD COLUMN profit NUMERIC,
ADD COLUMN movie_verdict TEXT;

UPDATE movie_clean
SET profit = CASE
        WHEN revenue = 0 OR budget = 0 THEN NULL
        ELSE revenue - budget
    END,
    movie_verdict = CASE
        WHEN revenue IS NULL OR budget IS NULL
             OR revenue = 0 OR budget = 0 THEN 'unknown'
        WHEN revenue > budget THEN 'hit'
        ELSE 'flop'
    END;

select count(movie_verdict) as no_movie,
genre_1 
from movie_clean
where movie_verdict = 'flop'
group by genre_1


order by no_movie desc


 -- Does genre_1 + genre_2 as a combination (like Action + Adventure) earn more than a single genre?
  select sum(revenue) as prp ,
  case 
   when genre_1 is null or genre_2 is null then 'first'
   else 
     'second'
  end as "cate"
  from movie_clean
  group by cate

-- Which year had the highest total revenue?

ALTER TABLE movie_clean
ADD COLUMN years INTEGER;


UPDATE movie_clean
SET years = EXTRACT(YEAR FROM release_date);


SELECT release_date, years
FROM movie_clean
LIMIT 10;
select years, sum(revenue) as no_of
from movie_clean
group by years
order by no_of desc

--- extrcting month 
alter table movie_clean
add column months INTEGER;

update movie_clean
set months= extract(month from release_date);

select count(release_date) ,months from movie_clean
group by months


--- How has the average budget changed over the decades?
alter table movie_clean
add column decade integer;

update movie_clean 
set decade = extract (decade from release_date);
select decade , avg(budget) as av_budget
from movie_clean
group by decade 
order by av_budget desc

--Which month is best to release a movie (summer? December?)?
select months , avg(revenue) as profit
from movie_clean
group by months
order by profit desc

-- How many movies were released each year?
select count(original_title) as no_of , years
from movie_clean 
group by years
order by no_of desc

-- Do higher-rated movies earn more revenue?
select vote_average,revenue, original_title
from movie_clean 
order by revenue desc\

--Which movies have a high rating but low revenue (hidden gems)?
select vote_average, revenue , original_title
from movie_clean
where revenue > 100000 and vote_average>7
order by vote_average desc , revenue asc

-- Which movies are popular but have a poor rating?
select vote_average, revenue , original_title
from movie_clean
where revenue > 100000 and vote_average>7
order by  vote_average asc ,vote_average desc 

-- Does runtime affect rating or revenue (short vs long movies)?
SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY revenue) AS median_revenue,
       AVG(vote_average) AS avg_rating
FROM movie_clean
WHERE runtime between 120 and 150;
-- Which language earns the most revenue?
select sum(revenue) as av_rev,original_language
from movie_clean 
group by original_language
order by av_rev desc



   
 


	  
	