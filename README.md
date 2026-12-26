# Movie Data Analysis using SQL

## About
This project analyses a movie dataset using PostgreSQL to study
how genre, budget, release month and runtime relate to revenue,
profit and ratings.



## Tools
- PostgreSQL
- pgAdmin

## Dataset
## Dataset
- Source: [TMDB 5000 Movie Dataset (Kaggle)](https://www.kaggle.com/datasets/tmdb/tmdb-movie-metadata)
- Original data: The Movie Database (TMDB)
- Size: 4,803 movies, 20 columns
- Main columns: original_title, budget, revenue, genres,
  release_date, runtime, vote_average, vote_count

## Data Preparation
- Added `profit`, `movie_verdict` and `years` columns
- Treated a budget or revenue of 0 as missing data

## Questions Explored
1. Money: profit, loss, ROI, budget vs revenue
2. Genre: movie count, rating, flop risk, combinations
3. Time: yearly revenue, budget by decade, release month
4. Ratings: rating vs revenue, hidden gems, popularity
5. Other: runtime, language, production company and country

## Key Insights

1. **Animation earns the most:** It has a high average budget and
   the highest average revenue of all genres.
2. **Most common genres:** Drama and Comedy have the most movies.
3. **Highest rated genres:** Foreign, Western and History have the
   best average ratings.
4. **Best release months:** June and December perform best.
5. **Runtime:** Movies of 120-150 minutes perform best for profit,
   while movies over 3 hours have the highest ratings.

## Limitations
- Some budget and revenue values are missing
- Values are not adjusted for inflation
- Correlation does not prove cause

## Files
- `movie_analysis.sql`: all questions and queries

## Author
Govind Patak, BTech student
