-- Первичное знакомство с данными
SELECT *
FROM sqlite_schema;

SELECT *
FROM artists
LIMIT 10;

SELECT *
FROM albums
LIMIT 10;

SELECT *
FROM songs
LIMIT 10;

SELECT *
FROM song_artists
LIMIT 10;

SELECT *
FROM genres
LIMIT 10;

SELECT *
FROM song_genres
LIMIT 10;

SELECT *
FROM listening_logs
LIMIT 10;
--


-- Анализ таблицы genres
SELECT *
FROM genres
LIMIT 10;

SELECT COUNT(*)
FROM genres;

SELECT COUNT(genre_id)
FROM genres;

SELECT COUNT(DISTINCT genre_id)
FROM genres;

SELECT DISTINCT genre_id
FROM genres;

SELECT COUNT(name)
FROM genres;

SELECT COUNT(DISTINCT name)
FROM genres;

SELECT DISTINCT name
FROM genres;
--

-- Анализ таблицы artists
SELECT *
FROM artists
LIMIT 10;

SELECT COUNT(*)
FROM artists;

SELECT COUNT(artist_id)
FROM artists;

SELECT COUNT(DISTINCT artist_id)
FROM artists;

SELECT COUNT(name)
FROM artists;

SELECT COUNT(DISTINCT name)
FROM artists;

SELECT DISTINCT name
FROM artists;

SELECT COUNT(country)
FROM artists;

SELECT COUNT(DISTINCT country)
FROM artists;

SELECT DISTINCT country
FROM artists;
--


-- Анализ таблицы albums
SELECT *
FROM albums
LIMIT 10;

SELECT COUNT(*)
FROM albums;

SELECT COUNT(album_id)
FROM albums;

SELECT COUNT(DISTINCT album_id)
FROM albums;

SELECT COUNT(title)
FROM albums;

SELECT COUNT(DISTINCT title)
FROM albums;

SELECT DISTINCT title
FROM albums;

SELECT COUNT(release_year)
FROM albums;

SELECT COUNT(DISTINCT release_year)
FROM albums;

SELECT type
FROM pragma_table_info('albums')
WHERE name = 'release_year';

SELECT DISTINCT typeof(release_year)
FROM albums;

SELECT DISTINCT release_year
FROM albums
ORDER BY release_year;

SELECT
	*
FROM albums
GROUP BY title
HAVING COUNT(title) > 1;

SELECT
	*
FROM albums
WHERE title IN ('Lemonade', 'The Blueprint 3')
ORDER BY title;

SELECT artist_id
FROM albums
WHERE artist_id NOT IN (
	SELECT artist_id
	FROM artists
	WHERE artist_id IS NOT NULL
);
--


-- Анализ таблицы songs
SELECT *
FROM songs
LIMIT 10;

SELECT COUNT(*)
FROM songs;

SELECT COUNT(song_id)
FROM songs;

SELECT COUNT(DISTINCT song_id)
FROM songs;

SELECT COUNT(title)
FROM songs;

SELECT COUNT (DISTINCT title)
FROM songs;

SELECT DISTINCT title
FROM songs;

SELECT COUNT(release_year)
FROM songs;

SELECT COUNT(DISTINCT release_year)
FROM songs;

SELECT type
FROM pragma_table_info('songs')
WHERE name = 'release_year';

SELECT DISTINCT typeof(release_year)
FROM songs;

SELECT DISTINCT release_year
FROM songs
ORDER BY release_year;

SELECT *
FROM songs
GROUP BY title
HAVING COUNT(title) > 1;

SELECT *
FROM songs
WHERE title IN ('Don’t Hurt Yourself', 'Empire State of Mind')
ORDER BY title;

SELECT album_id
FROM songs
WHERE album_id NOT IN (
	SELECT album_id
	FROM albums
	WHERE album_id IS NOT NULL
);
--


-- Анализ таблицы listening_logs
SELECT *
FROM listening_logs
LIMIT 10;

SELECT COUNT(*)
FROM listening_logs;

SELECT COUNT(user_id)
FROM listening_logs;

SELECT COUNT(DISTINCT user_id)
FROM listening_logs;

SELECT COUNT(listen_time)
FROM listening_logs;

SELECT COUNT(DISTINCT listen_time)
FROM listening_logs;

SELECT type
FROM pragma_table_info('listening_logs')
WHERE name = 'listen_time';

SELECT DISTINCT typeof(listen_time)
FROM listening_logs;

SELECT COUNT(*)
FROM listening_logs
WHERE strftime('%Y-%m-%d %H:%M:%S', listen_time) IS NOT NULL;

SELECT COUNT(device)
FROM listening_logs;

SELECT COUNT(DISTINCT device)
FROM listening_logs;

SELECT DISTINCT device
FROM listening_logs;

SELECT COUNT(region)
FROM listening_logs;

SELECT COUNT(DISTINCT region)
FROM listening_logs;

SELECT DISTINCT region
FROM listening_logs
ORDER BY region;

SELECT song_id
FROM listening_logs
WHERE song_id NOT IN (
	SELECT song_id
	FROM songs
	WHERE song_id IS NOT NULL
);
--


-- Анализ таблицы song_artists
SELECT
	song_id,
	artist_id,
	COUNT(*) AS duplicate_count
FROM song_artists
GROUP BY
	song_id,
	artist_id
HAVING COUNT(*) > 1;

SELECT
	song_id
FROM song_artists
WHERE song_id NOT IN (
	SELECT song_id
	FROM songs
	WHERE song_id IS NOT NULL
);

SELECT
	artist_id
FROM song_artists
WHERE artist_id NOT IN (
	SELECT artist_id
	FROM artists
	WHERE artist_id IS NOT NULL
);
--


-- Анализ таблицы song_genres
SELECT
	song_id,
	genre_id,
	COUNT(*) AS duplicate_count
FROM song_genres
GROUP BY
	song_id,
	genre_id
HAVING COUNT(*) > 1;

SELECT
	song_id
FROM song_genres
WHERE song_id NOT IN (
	SELECT song_id
	FROM songs
	WHERE song_id IS NOT NULL
);

SELECT
	genre_id
FROM song_genres
WHERE genre_id NOT IN (
	SELECT genre_id
	FROM genres
	WHERE genre_id IS NOT NULL
);
--


-- Решение задачи 1
SELECT
	albums.title AS album,
	artists.name AS artist,
	COUNT(listening_logs.song_id) AS listens
FROM albums
INNER JOIN artists ON
	artists.artist_id = albums.artist_id
INNER JOIN songs ON
	songs.album_id = albums.album_id
INNER JOIN listening_logs ON
	listening_logs.song_id = songs.song_id
INNER JOIN song_genres ON
	song_genres.song_id = songs.song_id
INNER JOIN genres ON
	genres.genre_id = song_genres.genre_id
WHERE genres.name = 'Rock'
GROUP BY
	albums.album_id,
	albums.title,
	artists.name
ORDER BY listens DESC
LIMIT 1;
--


-- Решение задачи 2
WITH SongListens AS (
	SELECT
		song_id,
		COUNT(*) AS listens,
		NTILE(5) OVER(ORDER BY COUNT(*) DESC) AS group_rank
	FROM listening_logs
	GROUP BY song_id
),
Top20Percent AS (
	SELECT *
	FROM SongListens
	WHERE group_rank = 1
)
SELECT
	artists.name AS artist,
	COUNT(*) AS top_songs
FROM artists
INNER JOIN song_artists ON
	song_artists.artist_id = artists.artist_id
INNER JOIN Top20Percent ON
	Top20Percent.song_id = song_artists.song_id
GROUP BY
	artists.artist_id,
	artists.name
ORDER BY top_songs DESC
LIMIT 1;
--


-- Решение задачи 3
WITH collab_songs AS (
	SELECT song_id
	FROM song_artists
	GROUP BY song_id
	HAVING COUNT(*) > 1
)
SELECT
	albums.title AS album,
	artists.name AS artist,
	COUNT(songs.song_id) AS collab_count
FROM albums
INNER JOIN artists ON
	artists.artist_id = albums.artist_id
INNER JOIN songs ON
	songs.album_id = albums.album_id
INNER JOIN collab_songs ON
	collab_songs.song_id = songs.song_id
GROUP BY
	albums.album_id,
	albums.title,
	artists.name
ORDER BY collab_count DESC
LIMIT 1;
--


-- Решение задачи 4
SELECT
	strftime('%Y-%m', listen_time) AS year_month,
	COUNT(song_id) AS total_listens
FROM listening_logs
GROUP BY year_month
ORDER BY year_month;
--


-- Решение задачи 5
SELECT
	genres.name AS genre,
	listening_logs.region AS region,
	COUNT(listening_logs.song_id) AS total_listens
FROM listening_logs
INNER JOIN song_genres ON
	song_genres.song_id = listening_logs.song_id
INNER JOIN genres ON
	genres.genre_id = song_genres.genre_id
GROUP BY
	genres.name,
	listening_logs.region
ORDER BY
	listening_logs.region,
	genres.name;
--